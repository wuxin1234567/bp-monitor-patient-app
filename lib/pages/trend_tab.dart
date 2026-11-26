// Trend: a chart of the last 30 days and the list of readings.
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import '../api.dart';
import '../helpers.dart';

class TrendTab extends StatefulWidget {
  const TrendTab({super.key});

  @override
  State<TrendTab> createState() => _TrendTabState();
}

class _TrendTabState extends State<TrendTab> {
  Map<String, dynamic>? data;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final result = await apiGet('/patient/readings?days=30');
      if (mounted) setState(() => data = result);
    } on ApiError catch (e) {
      if (mounted) setState(() => error = e.message);
    }
  }

  // One line of the chart. The x value is the position of the reading (0 = oldest).
  LineChartBarData line(List readings, String field, Color color) {
    final spots = <FlSpot>[];
    for (int i = 0; i < readings.length; i++) {
      spots.add(FlSpot(i.toDouble(), (readings[i][field] as num).toDouble()));
    }
    return LineChartBarData(spots: spots, color: color, barWidth: 2.5, dotData: const FlDotData(show: false));
  }

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return loadingOrError(error, () {
        setState(() => error = null);
        load();
      });
    }
    // the server sends the newest first, the chart needs the oldest first
    final List readings = List.from(data!['readings']).reversed.toList();
    final double targetSys = (data!['target_sys'] as num).toDouble();
    final double targetDia = (data!['target_dia'] as num).toDouble();

    if (readings.isEmpty) {
      return const Center(child: Text('No readings yet. Add your first reading on the Home page.'));
    }

    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Last 30 days', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const Row(children: [
        Icon(Icons.circle, color: Colors.red, size: 12),
        Text(' Systolic   '),
        Icon(Icons.circle, color: Colors.blue, size: 12),
        Text(' Diastolic   '),
        Text('- - target', style: TextStyle(color: Colors.grey)),
      ]),
      const SizedBox(height: 12),
      SizedBox(
        height: 260,
        child: LineChart(LineChartData(
          minY: 50,
          maxY: 200,
          lineBarsData: [line(readings, 'systolic', Colors.red), line(readings, 'diastolic', Colors.blue)],
          extraLinesData: ExtraLinesData(horizontalLines: [
            HorizontalLine(y: targetSys, color: Colors.red.shade200, dashArray: [6, 6]),
            HorizontalLine(y: targetDia, color: Colors.blue.shade200, dashArray: [6, 6]),
          ]),
          titlesData: const FlTitlesData(
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40, interval: 25)),
          ),
        )),
      ),
      const SizedBox(height: 16),
      const Text('Readings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      for (final r in readings.reversed.take(20))
        ListTile(
          dense: true,
          leading: Icon(Icons.circle, color: levelColor(r['level']), size: 16),
          title: Text('${r['systolic']} / ${r['diastolic']}', style: const TextStyle(fontSize: 18)),
          subtitle: Text(formatTime(r['measured_at'])),
          trailing: Text(r['level'], style: TextStyle(color: levelColor(r['level']))),
        ),
    ]);
  }
}