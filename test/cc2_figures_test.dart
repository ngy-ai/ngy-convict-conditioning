import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngy_convict_conditioning/core/theme.dart';
import 'package:ngy_convict_conditioning/data/models/discipline.dart';
import 'package:ngy_convict_conditioning/data/seed/big_six_seed.dart';
import 'package:ngy_convict_conditioning/features/moves/move_guide_page.dart';

void main() {
  test('每个动作都有 1024×1024 剪影图', () {
    expect(kAllMoves.length, 121);
    final missing = <String>[];
    final badSize = <String>[];

    for (final move in kAllMoves) {
      final file = File(
        'assets/move_figures/${move.exercise.name}-${move.level}.png',
      );
      if (!file.existsSync()) {
        missing.add(file.path);
        continue;
      }
      final bytes = file.readAsBytesSync();
      final width = _uint32(bytes, 16);
      final height = _uint32(bytes, 20);
      if (width != 1024 || height != 1024) {
        badSize.add('${file.path} ${width}x$height');
      }
    }

    expect(missing, isEmpty, reason: '缺少剪影图');
    expect(badSize, isEmpty, reason: '剪影图尺寸应为 1024×1024');
  });

  testWidgets('第二部指导页显示对应剪影图', (tester) async {
    final move = MoveCatalog.of(Discipline.hanging, 1);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MoveGuidePage(move: move),
      ),
    );
    await tester.pump();

    final image = tester.widget<Image>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/move_figures/hanging-1.png',
      ),
    );
    expect((image.image as AssetImage).assetName, endsWith('hanging-1.png'));
  });
}

int _uint32(List<int> bytes, int offset) =>
    (bytes[offset] << 24) |
    (bytes[offset + 1] << 16) |
    (bytes[offset + 2] << 8) |
    bytes[offset + 3];
