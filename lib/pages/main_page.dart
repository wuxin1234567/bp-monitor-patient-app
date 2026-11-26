// The page after login: four tabs at the bottom.
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../api.dart';
import '../helpers.dart';
import 'home_tab.dart';
import 'trend_tab.dart';
import 'notifications_tab.dart';
import 'summary_tab.dart';

class MainPage extends StatefulWidget {
  final VoidCallback onLogout;
  const MainPage({super.key, required this.onLogout});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int tab = 0;
  int unread = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    checkNotifications();
    // ask the server for new notifications every 30 seconds
    timer = Timer.periodic(const Duration(seconds: 30), (_) => checkNotifications());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> checkNotifications() async {
    try {
      final data = await apiGet('/notifications');
      final int newUnread = data['unread'];
      if (!mounted) return;
      if (newUnread > unread && data['items'].isNotEmpty) {
        // a new notification arrived, show it like a reminder
        final newest = data['items'][0];
        showMessage(context, '${newest['title']}: ${newest['body']}');
      }
      setState(() => unread = newUnread);
    } on ApiError {
      // the server may be off for a moment, try again at the next check
    }
  }

  Future<void> doLogout() async {
    await logout();
    widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Hello, ${currentUser?['name'] ?? ''}', 'My blood pressure', 'Notifications', 'My week'];
    final pages = [
      const HomeTab(),
      const TrendTab(),
      NotificationsTab(onRead: () => setState(() => unread = 0)),
      const SummaryTab(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[tab]),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [IconButton(onPressed: doLogout, icon: const Icon(Icons.logout), tooltip: 'Log out')],
      ),
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (index) => setState(() => tab = index),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          const NavigationDestination(icon: Icon(Icons.show_chart), label: 'Trend'),
          NavigationDestination(
            icon: Badge(isLabelVisible: unread > 0, label: Text('$unread'), child: const Icon(Icons.notifications)),
            label: 'Notifications',
          ),
          const NavigationDestination(icon: Icon(Icons.calendar_month), label: 'My week'),
        ],
      ),
    );
  }
}