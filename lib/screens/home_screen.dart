import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';
import '../models/water_entry.dart';
import '../widgets/water_bottle_progress.dart';
import '../widgets/quick_add_buttons.dart';
import '../widgets/day_summary.dart';
import '../widgets/drink_selection_dialog.dart';
import '../widgets/drink_type_bar.dart';

class HomeScreen extends StatefulWidget {
  final double currentWater;
  final double dailyGoal;
  final List<WaterEntry> history;
  final Function(double) onAddWater;
  final Function(WaterEntry) onAddDrinkEntry;
  final VoidCallback onReset;
  final Function(WaterEntry) onRemoveEntry;
  final bool isDarkMode;

  const HomeScreen({
    Key? key,
    required this.currentWater,
    required this.dailyGoal,
    required this.history,
    required this.onAddWater,
    required this.onAddDrinkEntry,
    required this.onReset,
    required this.onRemoveEntry,
    required this.isDarkMode,
  }) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rippleAnimation;

  final List<String> _dailyTips = [
    "Stay hydrated to boost your energy levels throughout the day! 💪",
    "Drinking water helps maintain healthy skin and reduces dryness. ✨",
    "Proper hydration improves brain function and concentration. 🧠",
    "Water aids in digestion and prevents constipation. 🌿",
    "Hydration is key for regulating body temperature. 🌡️",
    "Drinking enough water can help control calories and reduce overeating. 🥗",
    "Water supports joint health and reduces the risk of injury. 🏃‍♂️",
    "Start your day with a glass of water to kickstart your metabolism. ☀️",
    "Carry a reusable bottle to remind yourself to sip regularly. ♻️",
    "Set hourly reminders to take small sips throughout the day. ⏰",
    "Drinking water before meals can help with portion control. 🍽️",
    "Drink water after exercise to replenish lost fluids. 🏋️‍♀️",
    "Warm water can soothe digestion, especially after heavy meals. ☕",
    "Cold water is refreshing and helps cool you down after activity. ❄️",
    "Hydration supports kidney function and helps flush out toxins. 💧",
    "Monitor urine color—pale yellow usually means good hydration. 🔍",
    "Good hydration can improve mood and reduce feelings of fatigue. 😊",
    "Pair drinking water with daily habits like brushing teeth to build routine. 🪥",
    "Hydration helps maintain healthy hair and nails. 💁‍♀️",
    "Set achievable daily water goals and celebrate small wins. 🎯",
  ];

  String _getDailyTip() {
    Random random = Random();
    return _dailyTips[random.nextInt(_dailyTips.length)];
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _scaleAnimation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.1), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.1, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _rippleAnimation = Tween(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _showAddWaterDialog() {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return DrinkSelectionDialog(
        onDrinkSelected: (entry) {
          widget.onAddDrinkEntry(entry);
          setState(() {
            _animationController.reset();
            _animationController.forward();
          });
        },
        isDarkMode: widget.isDarkMode, // Dodaj ten parametr
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    double progress = widget.currentWater / widget.dailyGoal;
    if (progress > 1.0) progress = 1.0;

    return Scaffold(
      backgroundColor: widget.isDarkMode ? Color(0xFF121212) : Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            bool isDesktop = constraints.maxWidth > 600;
            double horizontalPadding = isDesktop ? 40.0 : 20.0;
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Column(
                  children: [
                    // App Header
                    _buildAppHeader(isDesktop),

                    const SizedBox(height: 16),

                    // Daily Health Tip Box
                    _buildDailyTipCard(),

                    const SizedBox(height: 32),

                    // Progress visualization
                    WaterBottleProgress(
                      currentWater: widget.currentWater,
                      dailyGoal: widget.dailyGoal,
                      progress: progress,
                      animationController: _animationController,
                    ),

                    const SizedBox(height: 32),

                    // Drink type breakdown bar
                    DrinkTypeBar(
                      history: widget.history,
                      onRemoveEntry: widget.onRemoveEntry,
                      onAddEntry: widget.onAddDrinkEntry,
                      isDarkMode: widget.isDarkMode, // Dodaj ten parametr
                    ),

                    const SizedBox(height: 32),

                    // Quick add buttons section
                    _buildQuickAddSection(),

                    const SizedBox(height: 24),

                    // Main add water button
                    _buildMainAddButton(),

                    const SizedBox(height: 32),

                    // Day summary
                    DaySummary(
                      currentWater: widget.currentWater,
                      dailyGoal: widget.dailyGoal,
                      onReset: widget.onReset,
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAppHeader(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 0 : 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WaterMate',
                style: GoogleFonts.poppins(
                  fontSize: isDesktop ? 40 : 32,
                  fontWeight: FontWeight.bold,
                  color: widget.isDarkMode ? Colors.blue[300] : Colors.blue[900],
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Your personal hydration tracker 💧',
                style: GoogleFonts.poppins(
                  fontSize: isDesktop ? 16 : 14,
                  color: widget.isDarkMode ? Colors.blue[300] : Colors.blue[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Container(
            width: isDesktop ? 60 : 50,
            height: isDesktop ? 60 : 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[100]!, Colors.lightBlue[100]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/logo2.png',
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyTipCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.isDarkMode
              ? [Color(0xFF2D2D2D), Color(0xFF3D3D3D)]
              : [Colors.blue[50]!, Colors.lightBlue[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: widget.isDarkMode
                ? Colors.black.withOpacity(0.3)
                : Colors.blue.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: widget.isDarkMode
              ? Colors.grey.withOpacity(0.2)
              : Colors.blue.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: widget.isDarkMode ? Color(0xFF2D2D2D) : Colors.blue[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lightbulb_outlined,
              color: widget.isDarkMode ? Colors.blue[300] : Colors.blue[700],
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Health Tip 💡',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: widget.isDarkMode ? Colors.white : Colors.blue[900],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _getDailyTip(),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: widget.isDarkMode ? Colors.white70 : Colors.blue[800],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAddSection() {
    return Column(
      children: [
        Text(
          'Quick Water Add',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: widget.isDarkMode ? Colors.white : Colors.blue[800],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: widget.isDarkMode ? Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: widget.isDarkMode
                    ? Colors.black.withOpacity(0.2)
                    : Colors.blue.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: widget.isDarkMode
                  ? Colors.grey.withOpacity(0.2)
                  : Colors.blue.withOpacity(0.1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildQuickAddButton(250, Icons.local_drink_outlined),
              _buildQuickAddButton(500, Icons.water_drop_outlined),
              _buildQuickAddButton(1000, Icons.local_cafe_outlined),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAddButton(int amount, IconData icon) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.blue[100]!,
                Colors.lightBlue[100]!,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.2),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: IconButton(
            onPressed: () => widget.onAddWater(amount.toDouble()),
            icon: Icon(
              icon,
              size: 30,
              color: Colors.blue[700],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$amount ml',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: widget.isDarkMode ? Colors.white70 : Colors.blue[800],
          ),
        ),
      ],
    );
  }

  Widget _buildMainAddButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[500]!, Colors.lightBlue[700]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _showAddWaterDialog,
                borderRadius: BorderRadius.circular(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add,
                        size: 30,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add Custom Drink',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Water, Coffee, Tea, Juice, and more',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}