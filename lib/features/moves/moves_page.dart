import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/discipline.dart';
import '../../data/models/move.dart';
import '../../domain/progression.dart';
import '../../providers/app_providers.dart';

/// 动作库总览：第一部六艺与第二部专项分栏展示。
class MovesPage extends ConsumerWidget {
  const MovesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressAsync = ref.watch(moveProgressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('动作库')),
      body: progressAsync.when(
        data: (progress) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            const _BookHeading(
              book: BookVolume.one,
              title: '六艺 · 60 式',
              description: '俯卧撑、深蹲、引体向上、举腿、桥、倒立撑，每艺十式。'
                  '从第 1 式开始，达到当前式的高级标准后即可进阶。',
            ),
            const SizedBox(height: 12),
            for (final exercise in Discipline.core) ...[
              _ExerciseCard(
                progress: progress[exercise]!,
                onTap: () => context.push('/moves/${exercise.name}'),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 14),
            const _BookHeading(
              book: BookVolume.two,
              title: '第二部 · 9 个专项 · 61 式',
              description: '抓握、指尖、顺风旗、颈桥、小腿，以及桥式、直角式、'
                  '扭转式三诀。各专项式数不同，按书里的升级标准逐步推进。',
            ),
            const SizedBox(height: 12),
            for (final exercise in Discipline.extended) ...[
              _ExerciseCard(
                progress: progress[exercise]!,
                onTap: () => context.push('/moves/${exercise.name}'),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
      ),
    );
  }
}

class _BookHeading extends StatelessWidget {
  const _BookHeading({
    required this.book,
    required this.title,
    required this.description,
  });

  final BookVolume book;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSecond = book == BookVolume.two;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: isSecond
            ? theme.colorScheme.tertiaryContainer.withValues(alpha: 0.45)
            : theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isSecond
                    ? Icons.menu_book_outlined
                    : Icons.auto_stories_outlined,
                size: 18,
                color: isSecond
                    ? theme.colorScheme.onTertiaryContainer
                    : theme.colorScheme.onPrimaryContainer,
              ),
              const SizedBox(width: 8),
              Text(
                book.label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isSecond
                      ? theme.colorScheme.onTertiaryContainer
                      : theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              height: 1.55,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.progress, required this.onTap});

  final MoveProgress progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final move = progress.move;
    final exercise = move.exercise;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.6,
                    ),
                  ),
                ),
                child: Image.asset(
                  'assets/move_figures/${exercise.name}-${move.level}.png',
                  fit: BoxFit.contain,
                  cacheWidth: 168,
                  errorBuilder: (context, error, stackTrace) =>
                      _icon(theme, exercise),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            exercise.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          exercise.labelEn,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '第${move.level}式 · ${move.name}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _AchievementBadges(achieved: progress.achieved),
                        const Spacer(),
                        Text(
                          '共 ${exercise.moveCount} 式',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _icon(ThemeData theme, Discipline exercise) => Center(
        child: Icon(
          exercise.icon,
          size: 24,
          color: theme.colorScheme.primary.withValues(alpha: 0.55),
        ),
      );
}

class _AchievementBadges extends StatelessWidget {
  const _AchievementBadges({required this.achieved});

  final TargetLevel? achieved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        for (final level in TargetLevel.values) ...[
          _Badge(
            label: level.label,
            done: achieved != null && achieved!.index >= level.index,
            theme: theme,
          ),
          const SizedBox(width: 4),
        ],
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.done, required this.theme});

  final String label;
  final bool done;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final color = done ? theme.colorScheme.primary : theme.colorScheme.outline;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: done ? theme.colorScheme.primary.withValues(alpha: 0.14) : null,
        border: Border.all(color: color.withValues(alpha: done ? 0.6 : 0.5)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
