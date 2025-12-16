import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../screens/login_screen.dart';
import '../screens/settings_screen.dart';

class BaseLayout extends StatefulWidget {
  final Widget child;
  final String title;
  final Widget? floatingActionButton;

  const BaseLayout({
    Key? key,
    required this.child,
    required this.title,
    this.floatingActionButton,
  }) : super(key: key);

  @override
  _BaseLayoutState createState() => _BaseLayoutState();
}

class _BaseLayoutState extends State<BaseLayout> {
  int _selectedIndex = 0;
  final Map<String, int> _routeToIndex = {
    '/transactions': 0,
    '/budgets': 1,
    '/charts': 2,
    '/settings': 3,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentRoute = ModalRoute.of(context)?.settings.name;
    if (currentRoute != null && _routeToIndex.containsKey(currentRoute)) {
      setState(() {
        _selectedIndex = _routeToIndex[currentRoute]!;
      });
    }
  }

  void _logout(BuildContext context) async {
    final secureStorage = FlutterSecureStorage();
    await secureStorage.deleteAll();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  void _onTabTapped(int index) {
    if (index == _selectedIndex) return;
    final route = _routeToIndex.entries.firstWhere(
      (entry) => entry.value == index,
      orElse: () => const MapEntry('', -1),
    ).key;
    if (route.isNotEmpty) {
      Navigator.pushReplacementNamed(context, route);
    }
  }

  AppBar _buildAppBar() {
  return AppBar(
    elevation: 0,
    backgroundColor: Colors.blueAccent,
    title: Text(
      widget.title,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
    ),
    actions: [
      IconButton(
        icon: const Icon(Icons.settings, color: Colors.white, size: 30),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SettingsScreen()),
          );
        },
      ),
      IconButton(
        icon: const Icon(Icons.account_circle, color: Colors.white, size: 30),
        onPressed: () {
        },
      ),
      TextButton(
        onPressed: () => _logout(context),
        child: const Text('Logout', style: TextStyle(color: Colors.white, fontSize: 16)),
      ),
    ],
  );
}

  BottomNavigationBar _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _selectedIndex,
      onTap: _onTabTapped,
      backgroundColor: Colors.blueAccent,
      unselectedItemColor: Colors.white70,
      selectedItemColor: Colors.white,
      elevation: 8,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.list, size: 30),
          label: 'Transactions',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.attach_money, size: 30),
          label: 'Budget',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.pie_chart, size: 30),
          label: 'Charts',
        ),
      ],
      selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, color: Colors.white70),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: _buildAppBar(),
      body: widget.child,
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: widget.floatingActionButton,
    );
  }
}