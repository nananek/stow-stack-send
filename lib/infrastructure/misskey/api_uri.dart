import 'package:dio/dio.dart';

/// `https://host/api/<endpoint>` を組み立てる。
///
/// サブディレクトリ配備（`https://host/misskey`）でもパスを壊さない。
Uri apiUri(Uri base, List<String> segments) {
  final prefix = base.pathSegments.where((s) => s.isNotEmpty);
  return Uri(
    scheme: base.scheme,
    host: base.host,
    port: base.hasPort ? base.port : null,
    pathSegments: [...prefix, ...segments],
  );
}

Dio defaultDio() => Dio(
  BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    contentType: Headers.jsonContentType,
    responseType: ResponseType.json,
  ),
);
