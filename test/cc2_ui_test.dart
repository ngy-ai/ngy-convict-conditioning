import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngy_convict_conditioning/core/theme.dart';
import 'package:ngy_convict_conditioning/data/models/discipline.dart';
import 'package:ngy_convict_conditioning/data/models/workout_session.dart';
import 'package:ngy_convict_conditioning/domain/workout_stats.dart';
import 'package:ngy_convict_conditioning/features/moves/move_detail_page.dart';
import 'package:ngy_convict_conditioning/features/moves/moves_page.dart';
import 'package:ngy_convict_conditioning/providers/app_providers.dart';

class _DefaultLevels extends LevelsNotifier {
  @override
  Future<Map<Discipline, int>> build() async => {
        for (final exercise in Discipline.values) exercise: 1,
      };
}

void main() {
  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          levelsProvider.overrideWith(_DefaultLevels.new),
          statsProvider.overrideWith((ref) async => WorkoutStats(const [])),
          sessionsProvider.overrideWith(_EmptySessions.new),
        ],
        child: MaterialApp(theme: AppTheme.light(), home: page),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('动作库同时展示第一部与第二部', (tester) async {
    await pumpPage(tester, const MovesPage());

    expect(find.text('六艺 · 60 式'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('第二部 · 9 个专项 · 61 式'), 300);
    expect(find.text('第二部 · 9 个专项 · 61 式'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('悬吊'), 300);
    expect(find.text('悬吊'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('三诀 · 扭转式'), 300);
    expect(find.text('三诀 · 扭转式'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('第二部体系详情显示真实式数', (tester) async {
    await pumpPage(tester, const MoveDetailPage(exercise: Discipline.hanging));

    expect(find.text('悬吊 · 8式'), findsOneWidget);
    expect(find.text('8式阶梯'), findsOneWidget);
    expect(find.text('水平悬吊'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

class _EmptySessions extends SessionsNotifier {
  @override
  Future<List<WorkoutSession>> build() async => const [];
}
