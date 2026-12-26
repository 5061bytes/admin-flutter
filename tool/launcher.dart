import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karrgo_admin_f/core/ui/ui.dart';

/// Render the console's branded launcher tile for flutter_launcher_icons.
void main() {
  testWidgets('Render launcher tile', (tester) async {
    const crest = AssetImage('assets/figma/crest.png');
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size.square(1024);
    addTearDown(tester.view.reset);
    const key = ValueKey('launcher');
    await tester.pumpWidget(
      const RepaintBoundary(
        key: key,
        child: ColoredBox(
          color: navy,
          child: Center(
            child: Image(
              image: crest,
              height: 760,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => precacheImage(crest, tester.element(find.byKey(key))),
    );
    await tester.pumpAndSettle();
    final node = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
    await tester.runAsync(() async {
      final image = await node.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('build/previews/launcher.png');
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
  });
}
