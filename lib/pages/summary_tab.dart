// My week: the weekly summary.
import 'package:material_ui/material_ui.dart';
import '../api.dart';
import '../helpers.dart';

class SummaryTab extends StatefulWidget {
  const SummaryTab({super.key});

  @override
  State<SummaryTab> createState() => _SummaryTabState();
}

class _SummaryTabState extends State<SummaryTab> {
  Map<String, dynamic>? data;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final result = await apiGet('/patient/summary');
      if (mounted) setState(() => data = result);
    } on ApiError catch (e) {
      if (mounted) setState(() => error = e.message);
    }
  }

  Widget box(String label, String value, IconData icon) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 30),
        title: Text(label),
        trailing: Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return loadingOrError(error, () {
        setState(() => error = null);
        load();
      });
    }
    final d = data!;
    final mean = d['mean_sys'] == null ? '-' : '${d['mean_sys']} / ${d['mean_dia']}';
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('${formatTime(d['from'])}  to  ${formatTime(d['to'])}', style: const TextStyle(color: Colors.grey)),
      const SizedBox(height: 8),
      box('Readings taken', '${d['readings']}', Icons.monitor_heart),
      box('Average', mean, Icons.functions),
      box('Highest', d['highest'] ?? '-', Icons.arrow_upward),
      box('Above target', '${d['above_target']}', Icons.trending_up),
      box('Missed measurements', '${d['missed']}', Icons.event_busy),
      box('Medication taken', d['adherence'] == null ? '-' : '${d['adherence']}%', Icons.medication),
      box('Alerts', '${d['alerts']}', Icons.warning),
    ]);
  }
}