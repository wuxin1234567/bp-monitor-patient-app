// Notifications: reminders and messages from the system.
import 'package:material_ui/material_ui.dart';
import '../api.dart';
import '../helpers.dart';

class NotificationsTab extends StatefulWidget {
  final VoidCallback onRead;
  const NotificationsTab({super.key, required this.onRead});

  @override
  State<NotificationsTab> createState() => _NotificationsTabState();
}

class _NotificationsTabState extends State<NotificationsTab> {
  List? items;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final data = await apiGet('/notifications');
      if (mounted) setState(() => items = data['items']);
      // opening this page marks everything as read
      await apiPost('/notifications/read-all');
      widget.onRead();
    } on ApiError catch (e) {
      if (mounted) setState(() => error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (items == null) {
      return loadingOrError(error, () {
        setState(() => error = null);
        load();
      });
    }
    if (items!.isEmpty) {
      return const Center(child: Text('No notifications yet.'));
    }
    return RefreshIndicator(
      onRefresh: load,
      child: ListView(padding: const EdgeInsets.all(12), children: [
        for (final n in items!)
          Card(
            color: n['is_read'] ? null : Theme.of(context).colorScheme.primaryContainer,
            child: ListTile(
              leading: const Icon(Icons.notifications),
              title: Text(n['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${n['body']}\n${formatTime(n['created_at'])}'),
              isThreeLine: true,
            ),
          ),
      ]),
    );
  }
}