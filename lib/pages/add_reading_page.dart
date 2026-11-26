// Form to enter one blood pressure reading.
import 'package:material_ui/material_ui.dart';
import '../api.dart';
import '../helpers.dart';

class AddReadingPage extends StatefulWidget {
  const AddReadingPage({super.key});

  @override
  State<AddReadingPage> createState() => _AddReadingPageState();
}

class _AddReadingPageState extends State<AddReadingPage> {
  final systolic = TextEditingController();
  final diastolic = TextEditingController();
  final pulse = TextEditingController();
  final weight = TextEditingController();
  final note = TextEditingController();
  String error = '';
  bool busy = false;

  Future<void> save() async {
    final sys = int.tryParse(systolic.text);
    final dia = int.tryParse(diastolic.text);
    if (sys == null || dia == null) {
      setState(() => error = 'Please enter both numbers from your monitor.');
      return;
    }
    setState(() {
      error = '';
      busy = true;
    });
    try {
      final result = await apiPost('/patient/readings', {
        'systolic': sys,
        'diastolic': dia,
        'pulse': int.tryParse(pulse.text),
        'weight': double.tryParse(weight.text),
        'note': note.text,
      });
      if (!mounted) return;
      await showResult(result);
      if (mounted) Navigator.pop(context, true);
    } on ApiError catch (e) {
      setState(() {
        error = e.message;
        busy = false;
      });
    }
  }

  // Shows the level and the advice that the engine sent back.
  Future<void> showResult(Map result) {
    final reading = result['reading'];
    final color = levelColor(reading['level']);
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${reading['systolic']} / ${reading['diastolic']}',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 40, color: color, fontWeight: FontWeight.bold)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(reading['level'].toUpperCase(), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 12),
          Text(result['advice'], textAlign: TextAlign.center),
        ]),
        actions: [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  Widget numberField(String label, TextEditingController controller, {bool big = false}) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: TextStyle(fontSize: big ? 30 : 18),
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add a reading')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Sit quietly for 5 minutes, then type the numbers from your monitor: '
            'the top number is systolic, the bottom number is diastolic. Pulse and weight are optional.'),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: numberField('Systolic', systolic, big: true)),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Text('/', style: TextStyle(fontSize: 34))),
          Expanded(child: numberField('Diastolic', diastolic, big: true)),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: numberField('Pulse', pulse)),
          const SizedBox(width: 12),
          Expanded(child: numberField('Weight (kg)', weight)),
        ]),
        const SizedBox(height: 16),
        TextField(
          controller: note,
          decoration: const InputDecoration(labelText: 'Note (optional), e.g. headache', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        if (error != '') Text(error, style: const TextStyle(color: Colors.red)),
        const SizedBox(height: 12),
        SizedBox(
          height: 56,
          child: FilledButton(
            onPressed: busy ? null : save,
            child: const Text('Save reading', style: TextStyle(fontSize: 20)),
          ),
        ),
      ]),
    );
  }
}