import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stats_repository.dart';
import '../domain/weekly_focus.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.watch(statsRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: repository == null
          ? const _WeekChart(week: WeeklyFocus.empty, signedIn: false)
          : StreamBuilder<WeeklyFocus>(
              stream: repository.watchWeek(),
              builder: (context, snapshot) {
                return _WeekChart(
                  week: snapshot.data ?? WeeklyFocus.empty,
                  signedIn: true,
                );
              },
            ),
    );
  }
}

class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.week, required this.signedIn});

  final WeeklyFocus week;
  final bool signedIn;

  static const _labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          signedIn ? 'This week' : 'Sign in to see your streak.',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 220,
          child: BarChart(
            BarChartData(
              maxY: 60,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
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
                      return Text(_labels[index]);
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
                        color: scheme.primary,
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
      ],
    );
  }
}
