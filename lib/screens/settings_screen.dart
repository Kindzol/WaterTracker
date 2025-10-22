import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  final double dailyGoal;
  final Function(double) onGoalChanged;
  final VoidCallback onResetAllData;
  final VoidCallback onExportData;
  final bool isDarkMode;
  final Function(bool) onDarkModeChanged;

  const SettingsScreen({
    Key? key,
    required this.dailyGoal,
    required this.onGoalChanged,
    required this.onResetAllData,
    required this.onExportData,
    required this.isDarkMode,
    required this.onDarkModeChanged,
  }) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _goal;
  late bool _notificationsEnabled;
  late bool _darkModeEnabled;

  @override
  void initState() {
    super.initState();
    _goal = widget.dailyGoal;
    _notificationsEnabled = true;
    _darkModeEnabled = widget.isDarkMode;
  }

  @override
  void didUpdateWidget(SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDarkMode != _darkModeEnabled) {
      setState(() {
        _darkModeEnabled = widget.isDarkMode;
      });
    }
  }

  _updateGoal(double newGoal) {
    setState(() {
      _goal = newGoal;
    });
    widget.onGoalChanged(newGoal);
  }

  void _showResetConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
          surfaceTintColor: widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Reset All Data?',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: widget.isDarkMode ? Colors.blue[300] : Colors.blue[900],
            ),
          ),
          content: Text(
            'This will delete all your water intake history and reset your progress. This action cannot be undone.',
            style: GoogleFonts.poppins(
              color: widget.isDarkMode ? Colors.grey[300] : Colors.blue[800],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  color: widget.isDarkMode ? Colors.blue[300] : Colors.blue[700],
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                widget.onResetAllData();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.red[500],
                    content: Text(
                      'All data has been reset',
                      style: GoogleFonts.poppins(),
                    ),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Reset',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showGoalSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green[500],
        content: Text(
          'Daily goal updated to ${_goal.toInt()} ml',
          style: GoogleFonts.poppins(),
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  Color _getBackgroundColor() {
    return widget.isDarkMode ? Color(0xFF121212) : Colors.white;
  }

  Color _getCardColor() {
    return widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white;
  }

  Color _getPrimaryColor() {
    return widget.isDarkMode ? Colors.blue[300]! : Colors.blue[900]!;
  }

  Color _getSecondaryColor() {
    return widget.isDarkMode ? Colors.grey[300]! : Colors.blue[800]!;
  }

  Color _getAccentColor() {
    return widget.isDarkMode ? Colors.blue[400]! : Colors.blue[700]!;
  }

  Color _getContainerColor() {
    return widget.isDarkMode ? Color(0xFF2D2D2D) : Colors.blue[50]!;
  }

  Color _getIconBackgroundColor() {
    return widget.isDarkMode ? Colors.blue[800]!.withOpacity(0.3) : Colors.blue[100]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _getBackgroundColor(),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // App Header
              _buildAppHeader(),
              
              const SizedBox(height: 24),

              // Daily Goal Section
              _buildDailyGoalSection(),

              const SizedBox(height: 20),

              // Preferences Section
              _buildPreferencesSection(),

              const SizedBox(height: 20),

              // Data Management Section
              _buildDataManagementSection(),

              const SizedBox(height: 20),

              // About Section
              _buildAboutSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings ⚙️',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: _getPrimaryColor(),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Customize your experience',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: _getSecondaryColor(),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: widget.isDarkMode
                  ? LinearGradient(
                      colors: [Colors.blue[800]!, Colors.blue[600]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : LinearGradient(
                      colors: [Colors.blue[100]!, Colors.lightBlue[100]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(widget.isDarkMode ? 0.3 : 0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              Icons.settings_outlined,
              color: widget.isDarkMode ? Colors.blue[200] : Colors.blue[700],
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyGoalSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getContainerColor(),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getIconBackgroundColor(),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.flag_outlined,
                  color: _getAccentColor(),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Daily Water Goal',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _getPrimaryColor(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Set your daily water intake target',
            style: GoogleFonts.poppins(
              color: _getSecondaryColor(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: _goal.toInt().toString(),
                  decoration: InputDecoration(
                    labelText: 'Daily Goal (ml)',
                    labelStyle: GoogleFonts.poppins(
                      color: _getSecondaryColor(),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.blue.withOpacity(widget.isDarkMode ? 0.3 : 0.3),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: _getAccentColor()),
                    ),
                    suffixText: 'ml',
                    suffixStyle: GoogleFonts.poppins(
                      color: _getSecondaryColor(),
                    ),
                    filled: true,
                    fillColor: widget.isDarkMode ? Color(0xFF2D2D2D) : Colors.white,
                  ),
                  style: GoogleFonts.poppins(
                    color: _getPrimaryColor(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    double? newGoal = double.tryParse(value);
                    if (newGoal != null && newGoal > 0) {
                      _updateGoal(newGoal);
                    }
                  },
                  onFieldSubmitted: (value) {
                    _showGoalSuccessMessage();
                  },
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: widget.isDarkMode
                        ? [Colors.blue[600]!, Colors.blue[400]!]
                        : [Colors.blue[500]!, Colors.lightBlue[700]!],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  onPressed: _showGoalSuccessMessage,
                  icon: Icon(
                    Icons.check,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Recommended: 2000-3000 ml per day',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: _getSecondaryColor(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getContainerColor(),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getIconBackgroundColor(),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.tune_outlined,
                  color: _getAccentColor(),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Preferences',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _getPrimaryColor(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSettingSwitch(
            'Enable Notifications',
            'Get reminders to drink water',
            _notificationsEnabled,
            Icons.notifications_outlined,
            (value) {
              setState(() {
                _notificationsEnabled = value;
              });
            },
          ),
          const SizedBox(height: 12),
          _buildSettingSwitch(
            'Dark Mode',
            'Switch to dark theme',
            _darkModeEnabled,
            Icons.dark_mode_outlined,
            (value) {
              setState(() {
                _darkModeEnabled = value;
              });
              widget.onDarkModeChanged(value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingSwitch(String title, String subtitle, bool value, IconData icon, Function(bool) onChanged) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getIconBackgroundColor(),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: _getAccentColor(),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _getPrimaryColor(),
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: _getSecondaryColor(),
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: _getAccentColor(),
          ),
        ],
      ),
    );
  }

  Widget _buildDataManagementSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getContainerColor(),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getIconBackgroundColor(),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.storage_outlined,
                  color: _getAccentColor(),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Data Management',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _getPrimaryColor(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildActionButton(
            'Export Data',
            'Download your water intake history',
            Icons.file_download_outlined,
            Colors.green,
            widget.onExportData,
          ),
          const SizedBox(height: 12),
          _buildActionButton(
            'Reset All Data',
            'Clear all history and start fresh',
            Icons.delete_outline,
            Colors.red,
            _showResetConfirmationDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _getPrimaryColor(),
                        ),
                      ),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: _getSecondaryColor(),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: _getSecondaryColor(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAboutSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getContainerColor(),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _getIconBackgroundColor(),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.info_outlined,
                  color: _getAccentColor(),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'About',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _getPrimaryColor(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildAboutItem('App Version', 'WaterMate v1.0.0', Icons.apps_outlined),
          const SizedBox(height: 12),
          _buildAboutItem('Developed by', 'Your Health Team', Icons.people_outlined),
          const SizedBox(height: 12),
          _buildAboutItem('Contact', 'support@watermate.com', Icons.email_outlined),
        ],
      ),
    );
  }

  Widget _buildAboutItem(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getCardColor(),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.blue.withOpacity(widget.isDarkMode ? 0.2 : 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getIconBackgroundColor(),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: _getAccentColor(),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: _getSecondaryColor(),
                  ),
                ),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _getPrimaryColor(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}