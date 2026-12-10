import 'package:flutter/material.dart';

/// 动作所属的书目。
enum BookVolume {
  one('囚徒健身', '六艺'),
  two('囚徒健身2', '专项');

  const BookVolume(this.label, this.subtitle);

  final String label;
  final String subtitle;
}

/// 一个可独立进阶的训练体系（旧称「艺」）。
///
/// 第一部是六艺，每艺十式；第二部把抓握、侧链、颈、小腿与关节训练
/// 分成九个专项，每个专项的式数并不相同。
///
/// [firstMoveId] 给每个体系划出稳定的 ID 段：
/// 第一部沿用 1~60（`index * 10 + level`），第二部从 101 起每 20 个一段。
/// 这样旧记录、旧备份里的 moveId 不需要迁移。
enum Discipline {
  // ── 第一部 · 六艺 ──
  pushup('俯卧撑', 'Pushups', Icons.accessibility_new, BookVolume.one, 10, 1),
  squat(
    '深蹲',
    'Squats',
    Icons.airline_seat_legroom_extra,
    BookVolume.one,
    10,
    11,
  ),
  pullup('引体向上', 'Pull-ups', Icons.fitness_center, BookVolume.one, 10, 21),
  legRaise(
    '举腿',
    'Leg Raises',
    Icons.airline_seat_recline_normal,
    BookVolume.one,
    10,
    31,
  ),
  bridge('桥', 'Bridges', Icons.landscape_outlined, BookVolume.one, 10, 41),
  handstandPushup(
    '倒立撑',
    'Handstand Pushups',
    Icons.sports_gymnastics,
    BookVolume.one,
    10,
    51,
  ),

  // ── 第二部 · 专项 ──
  hanging('悬吊', 'Hanging', Icons.pan_tool_outlined, BookVolume.two, 8, 101),
  fingertipPushup(
    '指尖俯卧撑',
    'Fingertip Pushups',
    Icons.touch_app_outlined,
    BookVolume.two,
    10,
    121,
  ),
  flag('抓旗', 'Human Flag', Icons.outlined_flag, BookVolume.two, 8, 141),
  flagRaise('扬旗', 'Flag Press', Icons.flag, BookVolume.two, 8, 161),
  neck('颈桥', 'Neck Bridges', Icons.face_outlined, BookVolume.two, 4, 181),
  calf('小腿', 'Calves', Icons.directions_walk, BookVolume.two, 8, 201),
  bridgeTrifecta(
    '三诀 · 桥式',
    'Bridge',
    Icons.landscape_outlined,
    BookVolume.two,
    5,
    221,
  ),
  lSit(
    '三诀 · 直角式',
    'L-Sit',
    Icons.airline_seat_recline_normal,
    BookVolume.two,
    5,
    241,
  ),
  twist('三诀 · 扭转式', 'Twist', Icons.rotate_right, BookVolume.two, 5, 261);

  const Discipline(
    this.label,
    this.labelEn,
    this.icon,
    this.book,
    this.moveCount,
    this.firstMoveId,
  );

  final String label;
  final String labelEn;
  final IconData icon;
  final BookVolume book;

  /// 这个体系共有几式。
  final int moveCount;

  /// 第 1 式的全局 ID。
  final int firstMoveId;

  bool get isCore => book == BookVolume.one;

  int moveIdAt(int level) => firstMoveId + level - 1;

  /// 第一部六艺，顺序与旧版一致。
  static const List<Discipline> core = [
    pushup,
    squat,
    pullup,
    legRaise,
    bridge,
    handstandPushup,
  ];

  /// 第二部九个专项。
  static const List<Discipline> extended = [
    hanging,
    fingertipPushup,
    flag,
    flagRaise,
    neck,
    calf,
    bridgeTrifecta,
    lSit,
    twist,
  ];

  static List<Discipline> inBook(BookVolume book) =>
      values.where((e) => e.book == book).toList(growable: false);

  static Discipline? byNameOrNull(String name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }

  static Discipline fromName(String name) =>
      byNameOrNull(name) ?? Discipline.pushup;
}
