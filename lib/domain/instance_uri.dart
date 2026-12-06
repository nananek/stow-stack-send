/// 入力されたインスタンスのホスト名を、API を叩くためのベース URI に直す。
///
/// 受け付ける形は `misskey.io`、`https://misskey.io/`、`https://misskey.io`。
/// パス付き（サブディレクトリ配備）も通すが、クエリとフラグメントは捨てる。
///
/// 平文の http は既定で拒否する。トークンを平文で流さないため。
/// ただし開発・テスト用に [allowInsecureLocal] を立てたときだけ、
/// ループバックと Android エミュレータのホスト (10.0.2.2) に限って通す。
Uri? parseInstanceUri(String raw, {bool allowInsecureLocal = false}) {
  var text = raw.trim();
  if (text.isEmpty) {
    return null;
  }
  if (!text.contains('://')) {
    text = 'https://$text';
  }

  final uri = Uri.tryParse(text);
  if (uri == null || uri.host.isEmpty) {
    return null;
  }
  if (uri.userInfo.isNotEmpty) {
    return null;
  }
  if (uri.hasQuery || uri.hasFragment) {
    return null;
  }
  if (uri.scheme != 'https' && uri.scheme != 'http') {
    return null;
  }
  if (uri.scheme == 'http' && !(allowInsecureLocal && _isLoopback(uri.host))) {
    return null;
  }

  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  return Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    pathSegments: segments,
  );
}

bool _isLoopback(String host) =>
    host == 'localhost' ||
    host == '127.0.0.1' ||
    host == '::1' ||
    host == '10.0.2.2';

/// DB に保存した `host:port` から、API を叩くベース URI に戻す。
///
/// アカウント表は scheme を持たない（平文 http は開発時だけの逃げ道なので、
/// 保存する値に混ぜない）。既定は https。`allowInsecureLocal` のときだけ、
/// ループバックとエミュレータのホストに限って http に戻す。
Uri instanceBaseUri(String authority, {bool allowInsecureLocal = false}) {
  final insecure =
      allowInsecureLocal && _isLoopback(authority.split(':').first);
  return Uri.parse('${insecure ? 'http' : 'https'}://$authority');
}

/// 表示用の `host:port`。既定ポートは付けない。
String instanceAuthority(Uri base) {
  final defaultPort = base.scheme == 'https' ? 443 : 80;
  if (base.hasPort && base.port != defaultPort) {
    return '${base.host}:${base.port}';
  }
  return base.host;
}
