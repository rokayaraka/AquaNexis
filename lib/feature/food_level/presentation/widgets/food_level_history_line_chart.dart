import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../data/model/food_level_history_model.dart';

class FoodLevelHistoryLineChart extends StatelessWidget {
  const FoodLevelHistoryLineChart({required this.history, super.key});

  final List<FoodLevelHistoryModel> history;

  @override
  Widget build(BuildContext context) {
    final sortedHistory =
        history.where((item) => item.recordedAt != null).toList()
          ..sort((a, b) => a.recordedAt!.compareTo(b.recordedAt!));
    final firstTime = sortedHistory.isEmpty
        ? 0.0
        : (sortedHistory.first.recordedAt!.toLocal().millisecondsSinceEpoch /
                  Duration.millisecondsPerMinute)
              .toDouble();
    final lastTime = sortedHistory.isEmpty
        ? 0.0
        : (sortedHistory.last.recordedAt!.toLocal().millisecondsSinceEpoch /
                  Duration.millisecondsPerMinute)
              .toDouble();
    final spots = [
      for (final item in sortedHistory)
        FlSpot(
          (item.recordedAt!.toLocal().millisecondsSinceEpoch /
                  Duration.millisecondsPerMinute)
              .toDouble(),
          item.weight,
        ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: SizedBox(
        height: 240,
        child: ClipRRect(
          child: LineChart(
            LineChartData(
              minY: -100,
              maxY: 1100,
              minX: firstTime,
              maxX: lastTime > firstTime ? lastTime : firstTime + 1,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: true),

              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 42,
                    getTitlesWidget: (value, meta) => Text(
                      value.toInt().toString(),
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    interval: _bottomTitleInterval(firstTime, lastTime),
                    getTitlesWidget: (value, meta) {
                      final date = DateTime.fromMillisecondsSinceEpoch(
                        value.round() * Duration.millisecondsPerMinute,
                        isUtc: false,
                      ).toLocal();
                      return Text(
                        '${date.month}/${date.day}',
                        style: const TextStyle(fontSize: 10),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: _buildLineBars(spots),
            ),
          ),
        ),
      ),
    );
  }

  double _bottomTitleInterval(double firstTime, double lastTime) {
    final spanInMinutes = lastTime - firstTime;
    if (spanInMinutes <= 24 * 60) {
      return 60;
    }
    return 24 * 60;
  }

  List<LineChartBarData> _buildLineBars(List<FlSpot> spots) {
    if (spots.length < 2) return [];

    const threshold = 100.0;
    final bars = <LineChartBarData>[];
    var segmentSpots = <FlSpot>[spots.first];
    var isBelowThreshold = spots.first.y < threshold;

    void addSegment() {
      if (segmentSpots.length < 2) return;

      final color = isBelowThreshold ? Colors.red : Colors.green;
      bars.add(
        LineChartBarData(
          spots: segmentSpots,
          isCurved: false,
          color: color,
          barWidth: 1.5,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: color.withValues(alpha: 0.5),
          ),
        ),
      );
    }

    for (var index = 1; index < spots.length; index++) {
      final start = spots[index - 1];
      final end = spots[index];
      final endIsBelowThreshold = end.y < threshold;

      if (endIsBelowThreshold == isBelowThreshold) {
        segmentSpots.add(end);
        continue;
      }

      final crossingX =
          start.x +
          ((threshold - start.y) / (end.y - start.y)) * (end.x - start.x);
      final crossing = FlSpot(crossingX, threshold);
      segmentSpots.add(crossing);
      addSegment();

      isBelowThreshold = endIsBelowThreshold;
      segmentSpots = [crossing, end];
    }

    addSegment();
    return bars;
  }
}
