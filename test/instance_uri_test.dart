import 'package:flutter_test/flutter_test.dart';
import 'package:stowstacksend/domain/instance_uri.dart';

void main() {
  group('parseInstanceUri', () {
    test('ホスト名だけなら https を補う', () {
      expect(parseInstanceUri('misskey.io').toString(), 'https://misskey.io');
    });

    test('末尾スラッシュと空白を落とす', () {
      expect(
        parseInstanceUri('  https://misskey.io/  ').toString(),
        'https://misskey.io',
      );
    });

    test('ポートを保つ', () {
      final uri = parseInstanceUri('https://misskey.example:8443');
      expect(uri!.host, 'misskey.example');
      expect(uri.port, 8443);
    });

    test('サブディレクトリ配備のパスを保つ', () {
      final uri = parseInstanceUri('https://example.com/misskey/');
      expect(uri!.pathSegments, ['misskey']);
    });

    test('平文の http は既定で拒否する', () {
      expect(parseInstanceUri('http://misskey.io'), isNull);
    });

    test('allowInsecureLocal でも外部ホストの http は拒否する', () {
      expect(
        parseInstanceUri('http://misskey.io', allowInsecureLocal: true),
        isNull,
      );
    });

    test('allowInsecureLocal ならループバックとエミュレータの http を許す', () {
      expect(
        parseInstanceUri('http://127.0.0.1:8000', allowInsecureLocal: true),
        isNotNull,
      );
      expect(
        parseInstanceUri('http://10.0.2.2:8000', allowInsecureLocal: true),
        isNotNull,
      );
    });

    test('userinfo・クエリ・フラグメント・他の scheme は拒否する', () {
      expect(parseInstanceUri('https://u:p@misskey.io'), isNull);
      expect(parseInstanceUri('https://misskey.io/?x=1'), isNull);
      expect(parseInstanceUri('https://misskey.io/#x'), isNull);
      expect(parseInstanceUri('ftp://misskey.io'), isNull);
      expect(parseInstanceUri(''), isNull);
      expect(parseInstanceUri('   '), isNull);
    });
  });

  group('instanceAuthority', () {
    test('既定ポートは付けない', () {
      expect(instanceAuthority(Uri.parse('https://misskey.io')), 'misskey.io');
      expect(
        instanceAuthority(Uri.parse('https://misskey.io:443')),
        'misskey.io',
      );
    });

    test('既定でないポートは付ける', () {
      expect(
        instanceAuthority(Uri.parse('http://127.0.0.1:8000')),
        '127.0.0.1:8000',
      );
    });
  });
}
