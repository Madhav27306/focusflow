import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/auth_repository.dart';
import '../../focus/data/focus_session_repository.dart';
import '../../focus/domain/streak.dart';
import '../domain/weekly_focus.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authStateProvider).value != null;
    final sessions = ref.watch(sessionsProvider);
    final streak = ref.watch(streakProvider).value ?? Streak.empty;

    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: !signedIn
          ? const Center(child: Text('Sign in to see your streak.'))
          : sessions.when(
              loading: () => const Center(
                child: CircularProgressIndicator.adaptive(),
              ),
              error: (error, _) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Could not load sessions.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              data: (items) {
                return _StatsBody(
                  week: summarizeSessions(items, DateTime.now()),
                  streak: streak,
                );
              },
            ),
    );
  }
}

class _StatsBody extends StatelessWidget {
  const _StatsBody({required this.week, required this.streak});

  final WeeklyFocus week;
  final Streak streak;

  static const _labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final todayIndex = DateTime.now().toLocal().weekday - DateTime.monday;
    final peak = week.peakMinutes;
    final maxY = (peak == 0 ? 60 : peak).toDouble();
    final sunday = DateTime(
      week.weekStart.year,
      week.weekStart.month,
      week.weekStart.day + 6,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text('This week', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          '${_formatDay(week.weekStart)} – ${_formatDay(sunday)}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              maxY: maxY,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barTouchData: const BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: const AxisTitles(),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= _labels.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(_labels[index]),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < week.minutesByWeekday.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: week.minutesByWeekday[i].toDouble(),
                        color: i == todayIndex
                            ? scheme.primary
                            : scheme.primaryContainer,
                        width: 16,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Minutes focused each day',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Sessions',
                value: '${week.totalSessions}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Focus minutes',
                value: '${week.totalFocusMinutes}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Current streak',
                value: '${streak.currentStreak}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                label: 'Longest streak',
                value: '${streak.longestStreak}',
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _formatDay(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}';
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: scheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(value, style: theme.textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}
