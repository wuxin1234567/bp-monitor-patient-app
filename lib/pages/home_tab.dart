// Home: latest reading, alerts and today's tasks.
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../api.dart';
import '../helpers.dart';
import 'add_reading_page.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
    Map<String, dynamic>? data;
  String? error;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    load();
    // refresh every 30 seconds, so a resolved alert disappears by itself
    timer = Timer.periodic(const Duration(seconds: 30), (_) => load());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final result = await apiGet('/patient/home');
      if (mounted) setState(() => data = result);
    } on ApiError catch (e) {
      if (mounted) setState(() => error = e.message);
    }
  }

  Future<void> addReading() async {
    final saved = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddReadingPage()));
    if (saved == true) load();
  }

  Future<void> takeMedication(int scheduleId) async {
    try {
      await apiPost('/patient/medications/$scheduleId/take');
      if (mounted) showMessage(context, 'Recorded. Well done!');
      load();
    } on ApiError catch (e) {
      if (mounted) showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return loadingOrError(error, () {
        setState(() => error = null);
        load();
      });
    }
    final latest = data!['latest'];
    final List alerts = data!['alerts'];
    final List slots = data!['slots'];

    return RefreshIndicator(
      onRefresh: load,
      child: ListView(padding: const EdgeInsets.all(16), children: [
        // ----- latest reading -----
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              const Text('Latest reading'),
              Text(
                latest == null ? '-- / --' : '${latest['systolic']} / ${latest['diastolic']}',
                style: TextStyle(fontSize: 46, fontWeight: FontWeight.bold, color: levelColor(latest?['level'])),
              ),
              if (latest != null)
                Text('${latest['level'].toUpperCase()} · ${formatTime(latest['measured_at'])}',
                    style: TextStyle(color: levelColor(latest['level']), fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text(data!['advice'], textAlign: TextAlign.center),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: addReading,
                  icon: const Icon(Icons.add),
                  label: const Text('Add a reading', style: TextStyle(fontSize: 19)),
                ),
              ),
            ]),
          ),
        ),

        // ----- alerts -----
        for (final alert in alerts)
          Card(
            color: alert['level'] == 2 ? Colors.red.shade50 : Colors.orange.shade50,
            child: ListTile(
              leading: Icon(Icons.warning, color: alert['level'] == 2 ? Colors.red : Colors.orange),
              title: Text(alert['level'] == 2 ? 'Your clinic has been informed' : 'Your caregiver has been informed'),
              subtitle: Text(alert['reason']),
            ),
          ),

        // ----- today's tasks -----
        const Padding(
          padding: EdgeInsets.only(top: 12, bottom: 4),
          child: Text('Today', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        if (slots.isEmpty) const Text('Your clinic has not set a schedule yet.'),
        for (final slot in slots)
          Card(
            child: ListTile(
              leading: Icon(slot['kind'] == 'bp' ? Icons.monitor_heart : Icons.medication, size: 32),
              title: Text(slot['kind'] == 'bp' ? 'Measure blood pressure' : slot['med_name']),
              subtitle: Text(slot['time_of_day']),
              trailing: slotButton(slot),
            ),
          ),
      ]),
    );
  }

  // "Done", "Missed" or a button for a task that is still open
  Widget slotButton(Map slot) {
    if (slot['status'] == 'done') {
      return const Icon(Icons.check_circle, color: Colors.green, size: 32);
    }
    final label = slot['kind'] == 'bp' ? 'Measure' : 'Taken';
    final action = slot['kind'] == 'bp' ? addReading : () => takeMedication(slot['schedule_id']);
    if (slot['status'] == 'missed') {
      return OutlinedButton(onPressed: action, child: Text('Missed · $label'));
    }
    return FilledButton(onPressed: action, child: Text(label));
  }
}