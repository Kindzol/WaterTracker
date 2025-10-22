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
  bool _isDarkMode = false;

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
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;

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
    prefs.setBool('isDarkMode', _isDarkMode);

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
      DateTime now = DateTime.now();
      DateTime startOfDay = DateTime(now.year, now.month, now.day);
      DateTime endOfDay = startOfDay.add(Duration(days: 1));
      _history.removeWhere((entry) =>
          entry.dateTime.isAfter(startOfDay) &&
          entry.dateTime.isBefore(endOfDay) &&
          !entry.isReset);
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

  void _toggleDarkMode(bool value) {
    setState(() {
      _isDarkMode = value;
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
        isDarkMode: _isDarkMode,
      ),
      StatisticsScreen(history: _history, isDarkMode: _isDarkMode),
      HistoryScreen(history: _history, isDarkMode: _isDarkMode),
      AutoCalculationScreen(onGoalCalculated: _setDailyGoal, isDarkMode: _isDarkMode),
      SettingsScreen(
        dailyGoal: _dailyGoal,
        onGoalChanged: _setDailyGoal,
        onResetAllData: _resetAllData,
        onExportData: _exportData,
        isDarkMode: _isDarkMode,
        onDarkModeChanged: _toggleDarkMode,
      ),
    ];

    return MaterialApp(
      title: 'WaterMate',
      theme: _isDarkMode ? _buildDarkTheme() : _buildLightTheme(),
      home: _isFirstTime 
          ? WelcomeScreen(
              onGetStarted: _onGetStarted,
              isDarkMode: _isDarkMode,
            ) 
          : _buildResponsiveLayout(_screens),
      routes: {
        '/home': (context) => _buildResponsiveLayout(_screens),
      },
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      primarySwatch: Colors.blue,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue[800],
        elevation: 0,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue[700],
        unselectedItemColor: Colors.grey[600],
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      primarySwatch: Colors.blue,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: Color(0xFF121212),
      appBarTheme: AppBarTheme(
        backgroundColor: Color(0xFF1E1E1E),
        elevation: 0,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF1E1E1E),
        selectedItemColor: Colors.blue[300],
        unselectedItemColor: Colors.grey[400],
      ),
      cardTheme: CardThemeData(
        color: Color(0xFF1E1E1E),
        elevation: 2,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Color(0xFF1E1E1E),
      ),
    );
  }

  Widget _buildResponsiveLayout(List<Widget> screens) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isDesktop = constraints.maxWidth > 600;
        return Scaffold(
          backgroundColor: _isDarkMode ? Color(0xFF121212) : Colors.white,
          body: Row(
            children: [
              if (isDesktop) _buildDesktopNavigationBar(),
              Expanded(
                child: Container(
                  color: _isDarkMode ? Color(0xFF121212) : Colors.white,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isDesktop ? 800 : double.infinity),
                      child: screens[_selectedIndex],
                    ),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: isDesktop ? null : _buildMobileNavigationBar(),
        );
      },
    );
  }

  Widget _buildDesktopNavigationBar() {
    return Container(
      width: 100,
      decoration: BoxDecoration(
        color: _isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: _isDarkMode 
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(2, 0),
          ),
        ],
        border: Border(
          right: BorderSide(
            color: _isDarkMode 
                ? Colors.grey.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          const SizedBox(height: 30),
          _buildDesktopNavItem(
            index: 0,
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
            label: 'Home',
          ),
          _buildDesktopNavItem(
            index: 1,
            icon: Icons.bar_chart_outlined,
            activeIcon: Icons.bar_chart,
            label: 'Stats',
          ),
          _buildDesktopNavItem(
            index: 2,
            icon: Icons.history_outlined,
            activeIcon: Icons.history,
            label: 'History',
          ),
          _buildDesktopNavItem(
            index: 3,
            icon: Icons.calculate_outlined,
            activeIcon: Icons.calculate,
            label: 'Auto Calc',
          ),
          _buildDesktopNavItem(
            index: 4,
            icon: Icons.settings_outlined,
            activeIcon: Icons.settings,
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    bool isSelected = _selectedIndex == index;
    
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onItemTapped(index),
          splashColor: Colors.blue.withOpacity(0.1),
          highlightColor: Colors.blue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
            decoration: BoxDecoration(
              color: isSelected 
                  ? (_isDarkMode ? Colors.blue[800]!.withOpacity(0.3) : Colors.blue[50])
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: isSelected
                      ? BoxDecoration(
                          gradient: LinearGradient(
                            colors: _isDarkMode
                                ? [Colors.blue[600]!, Colors.blue[400]!]
                                : [Colors.blue[500]!, Colors.lightBlue[700]!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(_isDarkMode ? 0.4 : 0.3),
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
                    size: 22,
                    color: isSelected 
                        ? Colors.white 
                        : _isDarkMode 
                            ? Colors.blue[300]!.withOpacity(0.7)
                            : Colors.blue[700]!.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected 
                        ? (_isDarkMode ? Colors.blue[200] : Colors.blue[800])
                        : _isDarkMode 
                            ? Colors.blue[300]!.withOpacity(0.7)
                            : Colors.blue[700]!.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileNavigationBar() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: _isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: _isDarkMode
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, -2),
          ),
        ],
        border: Border(
          top: BorderSide(
            color: _isDarkMode
                ? Colors.grey.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildMobileNavItem(
            index: 0,
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
            label: 'Home',
          ),
          _buildMobileNavItem(
            index: 1,
            icon: Icons.bar_chart_outlined,
            activeIcon: Icons.bar_chart,
            label: 'Stats',
          ),
          _buildMobileNavItem(
            index: 2,
            icon: Icons.history_outlined,
            activeIcon: Icons.history,
            label: 'History',
          ),
          _buildMobileNavItem(
            index: 3,
            icon: Icons.calculate_outlined,
            activeIcon: Icons.calculate,
            label: 'Auto Calc',
          ),
          _buildMobileNavItem(
            index: 4,
            icon: Icons.settings_outlined,
            activeIcon: Icons.settings,
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildMobileNavItem({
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
                            colors: _isDarkMode
                                ? [Colors.blue[600]!, Colors.blue[400]!]
                                : [Colors.blue[500]!, Colors.lightBlue[700]!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(_isDarkMode ? 0.4 : 0.3),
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
                    color: isSelected 
                        ? Colors.white 
                        : _isDarkMode 
                            ? Colors.blue[300]!.withOpacity(0.7)
                            : Colors.blue[700]!.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected 
                        ? (_isDarkMode ? Colors.blue[200] : Colors.blue[800])
                        : _isDarkMode 
                            ? Colors.blue[300]!.withOpacity(0.7)
                            : Colors.blue[700]!.withOpacity(0.7),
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