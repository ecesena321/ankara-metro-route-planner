import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class StationDonutChart extends StatelessWidget {
  const StationDonutChart({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: PieChart(
        PieChartData(
          centerSpaceRadius: 65,
          sectionsSpace: 2,

          sections: [
            PieChartSectionData(
              value: 40,
              title: "Kızılay",
              color: Colors.red,
            ),
            PieChartSectionData(
              value: 25,
              title: "Ulus",
              color: Colors.blue,
            ),
            PieChartSectionData(
              value: 20,
              title: "Batıkent",
              color: Colors.green,
            ),
            PieChartSectionData(
              value: 15,
              title: "ODTÜ",
              color: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }
}