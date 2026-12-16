import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class HourlyDensityChart extends StatelessWidget {
  const HourlyDensityChart({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: BarChart(
        BarChartData(
          maxY: 15,
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: false),

          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),

            leftTitles: AxisTitles(
              axisNameWidget: const Text("Bildirim"),
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 35,
              ),
            ),

            bottomTitles: AxisTitles(
              axisNameWidget: const Text("Saat"),
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  switch (value.toInt()) {
                    case 8:
                      return const Text("08");
                    case 12:
                      return const Text("12");
                    case 17:
                      return const Text("17");
                    case 18:
                      return const Text("18");
                    default:
                      return const SizedBox();
                  }
                },
              ),
            ),
          ),

          barGroups: [
            BarChartGroupData(
              x: 8,
              barRods: [
                BarChartRodData(
                  toY: 5,
                  color: Colors.green,
                ),
              ],
            ),
            BarChartGroupData(
              x: 12,
              barRods: [
                BarChartRodData(
                  toY: 7,
                  color: Colors.blue,
                ),
              ],
            ),
            BarChartGroupData(
              x: 17,
              barRods: [
                BarChartRodData(
                  toY: 12,
                  color: Colors.orange,
                ),
              ],
            ),
            BarChartGroupData(
              x: 18,
              barRods: [
                BarChartRodData(
                  toY: 14,
                  color: Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}