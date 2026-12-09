import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stowstacksend/presentation/widgets/media_thumb.dart';

/// 実在する画像を一時ディレクトリに置く（デコードできることが確実なもの）。
///
/// widget テストの fake async では非同期 I/O が返らないので、同期で書く。
String _writePng() {
  final dir = Directory.systemTemp.createTempSync('media_thumb_test');
  final path = '${dir.path}/a.png';
  File('assets/icon/icon.png').copySync(path);
  return path;
}

void main() {
  testWidgets('サムネイルは切り抜かない（contain）', (tester) async {
    final path = _writePng();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Center(child: MediaThumb(path: path))),
      ),
    );
    await tester.pump();

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.fit, BoxFit.contain);
  });

  testWidgets('タップで拡大し、× で閉じられる', (tester) async {
    final path = _writePng();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: MediaThumb(path: path, alt: 'ねこの写真')),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(MediaThumb));
    await tester.pumpAndSettle();

    // 拡大表示（alt も出る）。
    expect(find.byKey(const Key('media-preview-close')), findsOneWidget);
    expect(find.text('ねこの写真'), findsOneWidget);

    await tester.tap(find.byKey(const Key('media-preview-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('media-preview-close')), findsNothing);
  });

  testWidgets('背景タップでも閉じられる', (tester) async {
    final path = _writePng();
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: Center(child: MediaThumb(path: path)))),
    );
    await tester.pump();

    await tester.tap(find.byType(MediaThumb));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('media-preview-close')), findsOneWidget);

    // ダイアログの外（左上の余白）をタップする。
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('media-preview-close')), findsNothing);
  });

  testWidgets('拡大は画面いっぱいで、× は画面の右上に固定される', (tester) async {
    final path = _writePng();
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: Center(child: MediaThumb(path: path)))),
    );
    await tester.pump();

    await tester.tap(find.byType(MediaThumb));
    await tester.pumpAndSettle();

    // Dialog の枠（insetPadding）で縮めない。
    expect(find.byType(Dialog), findsNothing);

    final view = tester.view;
    final size = Size(
      view.physicalSize.width / view.devicePixelRatio,
      view.physicalSize.height / view.devicePixelRatio,
    );
    final close = tester.getCenter(
      find.byKey(const Key('media-preview-close')),
    );
    expect(close.dx, greaterThan(size.width - 80));
    expect(close.dy, lessThan(80));
  });
}
