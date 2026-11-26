// Small helpers used on several pages.
import 'package:material_ui/material_ui.dart';

// "2026-11-23T19:40:00" -> "23 Nov 19:40"
String formatTime(String? text) {
  if (text == null) return '-';
  final d = DateTime.parse(text);
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.day} ${months[d.month - 1]} ${two(d.hour)}:${two(d.minute)}';
}

// Colour for a reading level: normal / elevated / high / critical
Color levelColor(String? level) {
  if (level == 'normal') return Colors.green.shade700;
  if (level == 'elevated') return Colors.amber.shade800;
  if (level == 'high') return Colors.deepOrange;
  if (level == 'critical') return Colors.red.shade800;
  return Colors.grey;
}

// A simple message at the bottom of the screen.
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

// Shown in the middle of a page while loading or when loading failed.
Widget loadingOrError(String? error, VoidCallback onRetry) {
  if (error == null) {
    return const Center(child: CircularProgressIndicator());
  }
  return Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(error, textAlign: TextAlign.center),
      const SizedBox(height: 12),
      FilledButton(onPressed: onRetry, child: const Text('Try again')),
    ]),
  );
}