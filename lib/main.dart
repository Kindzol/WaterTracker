import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/statistics_screen.dart';
import 'screens/history_screen.dart';
import 'screens/auto_calculation_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/welcome_screen.dart';
import 'models/water_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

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
  bool _isFirstTime = true;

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
      _isFirstTime = prefs.getBool('isFirstTime') ?? true;

      final historyJson = prefs.getStringList('waterHistory') ?? [];
      _history =
          historyJson.map((entry) => WaterEntry.fromJson(entry)).toList();
    });
  }

  _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setDouble('currentWater', _currentWater);
    prefs.setDouble('dailyGoal', _dailyGoal);
    prefs.setBool('isFirstTime', _isFirstTime);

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
      // Remove all entries for the current day
      DateTime now = DateTime.now();
      DateTime startOfDay = DateTime(now.year, now.month, now.day);
      DateTime endOfDay = startOfDay.add(Duration(days: 1));
      _history.removeWhere((entry) =>
          entry.dateTime.isAfter(startOfDay) &&
          entry.dateTime.isBefore(endOfDay) &&
          !entry.isReset);
      // Add reset entry
      _history.add(
          WaterEntry(amount: 0.0, dateTime: DateTime.now(), isReset: true));
    });
    _saveData();
  }

  _resetAllData() {
    setState(() {
      _currentWater = 0.0;
      _dailyGoal = 2000.0;
      _history.clear();
    });
    _saveData();
  }

  _removeEntry(WaterEntry entry) {
    setState(() {
      _currentWater -= entry.amount * entry.hydrationPercentage;
      _history.remove(entry);
    });
    _saveData();
  }

  _exportData() {
    // For now, just show a message. In a real app, this would export data.
    // Since we can't actually export files easily in Flutter without permissions,
    // we'll just show a snackbar.
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onGetStarted() {
    setState(() {
      _isFirstTime = false;
    });
    _saveData();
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
        onRemoveEntry: _removeEntry,
      ),
      StatisticsScreen(history: _history),
      HistoryScreen(history: _history),
      AutoCalculationScreen(onGoalCalculated: _setDailyGoal),
      SettingsScreen(
        dailyGoal: _dailyGoal,
        onGoalChanged: _setDailyGoal,
        onResetAllData: _resetAllData,
        onExportData: _exportData,
      ),
    ];

    return MaterialApp(
      title: 'WaterMate',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        useMaterial3: true,
      ),
      home: _isFirstTime ? WelcomeScreen(onGetStarted: _onGetStarted) : Scaffold(
        body: _screens[_selectedIndex],
        bottomNavigationBar: _buildCustomNavigationBar(),
      ),
      routes: {
        '/home': (context) => Scaffold(
          body: _screens[_selectedIndex],
          bottomNavigationBar: _buildCustomNavigationBar(),
        ),
      },
    );
  }

  Widget _buildCustomNavigationBar() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -2),
          ),
        ],
        border: Border(
          top: BorderSide(
            color: Colors.blue.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildNavItem(
            index: 0,
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
            label: 'Home',
          ),
          _buildNavItem(
            index: 1,
            icon: Icons.bar_chart_outlined,
            activeIcon: Icons.bar_chart,
            label: 'Stats',
          ),
          _buildNavItem(
            index: 2,
            icon: Icons.history_outlined,
            activeIcon: Icons.history,
            label: 'History',
          ),
          _buildNavItem(
            index: 3,
            icon: Icons.calculate_outlined,
            activeIcon: Icons.calculate,
            label: 'Auto Calc',
          ),
          _buildNavItem(
            index: 4,
            icon: Icons.settings_outlined,
            activeIcon: Icons.settings,
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    bool isSelected = _selectedIndex == index;
    
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onItemTapped(index),
          splashColor: Colors.blue.withOpacity(0.1),
          highlightColor: Colors.blue.withOpacity(0.05),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: isSelected
                      ? BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.blue[500]!, Colors.lightBlue[700]!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        )
                      : BoxDecoration(
                          color: Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                  child: Icon(
                    isSelected ? activeIcon : icon,
                    size: 20,
                    color: isSelected ? Colors.white : Colors.blue[700]!.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? Colors.blue[800] : Colors.blue[700]!.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}