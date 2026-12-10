import 'package:flutter_test/flutter_test.dart';
import 'package:ngy_convict_conditioning/data/models/discipline.dart';
import 'package:ngy_convict_conditioning/data/models/move.dart';
import 'package:ngy_convict_conditioning/data/models/training_plan.dart';
import 'package:ngy_convict_conditioning/data/models/workout_session.dart';
import 'package:ngy_convict_conditioning/data/seed/big_six_seed.dart';
import 'package:ngy_convict_conditioning/data/seed/cc2_seed.dart';
import 'package:ngy_convict_conditioning/domain/plan_generator.dart';
import 'package:ngy_convict_conditioning/domain/progression.dart';
import 'package:ngy_convict_conditioning/domain/workout_stats.dart';

void main() {
  group('动作库', () {
    test('第一部六艺各十式，第二部九个专项共 61 式', () {
      expect(kCoreMoves.length, 60);
      expect(kCc2Moves.length, 61);
      expect(kAllMoves.length, 121);
      for (final exercise in Discipline.core) {
        expect(MoveCatalog.ladder(exercise).length, 10);
      }
      expect(MoveCatalog.ladder(Discipline.hanging).length, 8);
      expect(MoveCatalog.ladder(Discipline.fingertipPushup).length, 10);
      expect(MoveCatalog.ladder(Discipline.flag).length, 8);
      expect(MoveCatalog.ladder(Discipline.flagRaise).length, 8);
      expect(MoveCatalog.ladder(Discipline.neck).length, 4);
      expect(MoveCatalog.ladder(Discipline.calf).length, 8);
      expect(MoveCatalog.ladder(Discipline.bridgeTrifecta).length, 5);
      expect(MoveCatalog.ladder(Discipline.lSit).length, 5);
      expect(MoveCatalog.ladder(Discipline.twist).length, 5);
    });

    test('每个动作 ID 唯一，第二部按体系分段', () {
      expect(kAllMoves.map((m) => m.id).toSet().length, kAllMoves.length);
      expect(MoveCatalog.of(Discipline.hanging, 1).id, 101);
      expect(MoveCatalog.of(Discipline.hanging, 8).id, 108);
      expect(MoveCatalog.of(Discipline.fingertipPushup, 1).id, 121);
      expect(MoveCatalog.of(Discipline.twist, 5).id, 265);
    });

    test('每一式都有非空指导与正数标准', () {
      for (final move in kAllMoves) {
        expect(move.guide.action.trim(), isNotEmpty, reason: move.name);
        expect(move.guide.analysis.trim(), isNotEmpty, reason: move.name);
        expect(move.guide.progression.trim(), isNotEmpty, reason: move.name);
        for (final level in TargetLevel.values) {
          final target = move.standard.of(level);
          expect(target.sets, greaterThan(0), reason: '${move.name} $level');
          expect(target.value, greaterThan(0), reason: '${move.name} $level');
        }
      }
    });

    test('按六艺与式可查询动作', () {
      final move = MoveCatalog.of(Discipline.pullup, 5);
      expect(move.name, '标准引体');
      expect(move.id, Discipline.pullup.firstMoveId + 4);
      expect(MoveCatalog.byIdOrNull(move.id), same(move));
    });

    test('倒立撑前两式为计时动作', () {
      expect(
        MoveCatalog.of(Discipline.handstandPushup, 2).metric,
        MoveMetric.seconds,
      );
      expect(
        MoveCatalog.of(Discipline.handstandPushup, 5).metric,
        MoveMetric.reps,
      );
    });

    test('第二部动作的计量方式与边界', () {
      expect(MoveCatalog.of(Discipline.hanging, 1).metric, MoveMetric.seconds);
      expect(MoveCatalog.of(Discipline.flagRaise, 3).metric, MoveMetric.reps);
      expect(MoveCatalog.of(Discipline.neck, 99).level, 4);
      expect(MoveCatalog.of(Discipline.neck, 4).isLast, isTrue);
      expect(MoveCatalog.of(Discipline.twist, 3).isLast, isFalse);
    });
  });

  group('进阶判定', () {
    final move = MoveCatalog.of(Discipline.pushup, 5);

    test('满足高级标准', () {
      final entries = [
        WorkoutEntry(moveId: move.id, sets: const [20, 20]),
      ];
      expect(Progression.meets(move, TargetLevel.advanced, entries), isTrue);
      expect(Progression.achievedLevel(move, entries), TargetLevel.advanced);
    });

    test('组数不足不算达标', () {
      final entries = [
        WorkoutEntry(moveId: move.id, sets: const [20]),
      ];
      expect(Progression.meets(move, TargetLevel.advanced, entries), isFalse);
    });

    test('单组未达高级标准时只算中级', () {
      final entries = [
        WorkoutEntry(moveId: move.id, sets: const [20, 12]),
      ];
      expect(Progression.meets(move, TargetLevel.advanced, entries), isFalse);
      expect(
        Progression.achievedLevel(move, entries),
        TargetLevel.intermediate,
      );
    });

    test('未达标准时建议冲击初级标准', () {
      final progress = Progression.evaluate(
        move: move,
        recentEntries: [
          WorkoutEntry(moveId: move.id, sets: const [3, 3]),
        ],
      );
      expect(progress.achieved, isNull);
      expect(progress.suggested, TargetLevel.beginner);
      expect(progress.canAdvance, isFalse);
    });

    test('达成高级标准且非最终式时可进阶', () {
      final progress = Progression.evaluate(
        move: move,
        recentEntries: [
          WorkoutEntry(moveId: move.id, sets: const [20, 20, 20]),
        ],
      );
      expect(progress.canAdvance, isTrue);
      expect(progress.suggested, TargetLevel.advanced);
    });
  });

  group('训练统计', () {
    test('汇总组数、总量与单组最佳', () {
      final stats = WorkoutStats([
        WorkoutSession(
          date: DateTime(2026, 10, 1),
          entries: [
            WorkoutEntry(moveId: 5, sets: const [20, 18, 15]),
            WorkoutEntry(moveId: 55, sets: const [8, 6]),
          ],
        ),
      ]);

      expect(stats.sessionCount, 1);
      expect(stats.trainedDays, 1);
      expect(stats.totalSets, 5);
      expect(stats.totalVolume, 67);
      expect(stats.totalsByMove[5]!.bestSet, 20);
      expect(stats.setsOf(Discipline.pushup), 3);
      expect(stats.setsOf(Discipline.handstandPushup), 2);
    });

    test('按日期取当天记录', () {
      final stats = WorkoutStats([
        WorkoutSession(date: DateTime(2026, 10, 1), entries: const []),
        WorkoutSession(date: DateTime(2026, 9, 30), entries: const []),
      ]);
      expect(stats.sessionOn(DateTime(2026, 10, 1))?.date.day, 1);
      expect(stats.sessionOn(DateTime(2026, 9, 29)), isNull);
    });
  });

  group('计划生成', () {
    test('新血计划每周 3 练，六艺全练', () {
      final plan = PlanGenerator.build(
        template: PlanTemplate.newBlood,
        daysPerWeek: 3,
      );
      expect(plan.daysPerWeek, 3);
      expect(plan.days.length, 1);
      expect(plan.days.first.exercises.length, 6);
    });

    test('好习惯计划推拉交替', () {
      final plan = PlanGenerator.build(
        template: PlanTemplate.goodBehavior,
        daysPerWeek: 6,
      );
      expect(plan.daysPerWeek, 6);
      expect(plan.days.length, 2);
      expect(plan.days[0].exercises.contains(Discipline.pullup), isFalse);
      expect(plan.days[1].exercises.contains(Discipline.pullup), isTrue);
    });

    test('老手计划每天专攻一艺', () {
      final plan = PlanGenerator.build(
        template: PlanTemplate.veteran,
        daysPerWeek: 6,
      );
      expect(plan.days.length, 6);
      for (final day in plan.days) {
        expect(day.exercises.length, 1);
      }
    });

    test('第二部计划三组专项轮换', () {
      final plan = PlanGenerator.build(
        template: PlanTemplate.cc2,
        daysPerWeek: 3,
      );
      expect(plan.days.length, 3);
      expect(plan.daysPerWeek, 3);
      expect(plan.days[0].exercises, contains(Discipline.hanging));
      expect(plan.days[1].exercises, contains(Discipline.flag));
      expect(plan.days[2].exercises, contains(Discipline.lSit));
      expect(plan.days[0].exercises.length, 3);
    });

    test('任务按用户当前所在式解析', () {
      final plan = PlanGenerator.build(
        template: PlanTemplate.newBlood,
        daysPerWeek: 3,
      );
      final tasks = PlanGenerator.resolveTasks(
        exercises: plan.days.first.exercises,
        plan: plan,
        levels: {for (final e in Discipline.values) e: 3},
      );
      expect(tasks.first.move.level, 3);
      expect(tasks.first.sets, plan.setsPerExercise);
      expect(
        tasks.first.targetValue,
        tasks.first.move.standard.of(plan.targetLevel).value,
      );
    });

    test('今天属于哪个训练日', () {
      final plan = PlanGenerator.build(
        template: PlanTemplate.newBlood,
        daysPerWeek: 3,
      );
      // 周一、周三、周五训练
      expect(plan.dayFor(DateTime(2026, 10, 12))?.label, '全身 · 六艺');
      expect(plan.dayFor(DateTime(2026, 10, 13)), isNull);
    });
  });
}
