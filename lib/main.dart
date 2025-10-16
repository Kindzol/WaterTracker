import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/history_screen.dart';
import 'screens/auto_calculation_screen.dart';
import 'screens/settings_screen.dart';
import 'models/water_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(WaterTrackerApp());
}

class WaterTrackerApp extends StatefulWidget {
  @override
  _WaterTrackerAppState createState() => _WaterTrackerAppState();
}

class _WaterTrackerAppState extends State<WaterTrackerApp> {
  int _selectedIndex = 0;
  double _currentWater = 0.0;
  double _dailyGoal = 2000.0;
  List<WaterEntry> _history = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentWater = prefs.getDouble('currentWater') ?? 0.0;
      _dailyGoal = prefs.getDouble('dailyGoal') ?? 2000.0;

      final historyJson = prefs.getStringList('waterHistory') ?? [];
      _history =
          historyJson.map((entry) => WaterEntry.fromJson(entry)).toList();
    });
  }

  _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setDouble('currentWater', _currentWater);
    prefs.setDouble('dailyGoal', _dailyGoal);

    final historyJson = _history.map((entry) => entry.toJson()).toList();
    prefs.setStringList('waterHistory', historyJson);
  }

  _addWater(double amount) {
    setState(() {
      _currentWater += amount;
      _history.add(WaterEntry(amount: amount, dateTime: DateTime.now()));
    });
    _saveData();
  }

  _addDrinkEntry(WaterEntry entry) {
    setState(() {
      _currentWater += entry.amount * entry.hydrationPercentage;
      _history.add(entry);
    });
    _saveData();
  }

  _setDailyGoal(double newGoal) {
    setState(() {
      _dailyGoal = newGoal;
    });
    _saveData();
  }

  _resetDaily() {
    setState(() {
      _currentWater = 0.0;
      _history.add(
          WaterEntry(amount: 0.0, dateTime: DateTime.now(), isReset: true));
    });
    _saveData();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> _screens = [
      HomeScreen(
        currentWater: _currentWater,
        dailyGoal: _dailyGoal,
        history: _history,
        onAddWater: _addWater,
        onAddDrinkEntry: _addDrinkEntry,
        onReset: _resetDaily,
      ),
      StatisticsScreen(history: _history),
      HistoryScreen(history: _history),
      AutoCalculationScreen(onGoalCalculated: _setDailyGoal),
      SettingsScreen(dailyGoal: _dailyGoal, onGoalChanged: _setDailyGoal),
    ];

    return MaterialApp(
      title: 'Water Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true,
      ),
      home: Scaffold(
        body: _screens[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'Statistics',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: 'History',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calculate),
              label: 'Auto Calc',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.blue[800],
          unselectedItemColor: Colors.grey[600],
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}
