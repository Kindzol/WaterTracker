import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';
import '../models/water_entry.dart';
import '../widgets/water_bottle_progress.dart';
import '../widgets/quick_add_buttons.dart';
import '../widgets/day_summary.dart';
import '../widgets/drink_selection_dialog.dart';

class HomeScreen extends StatefulWidget {
  final double currentWater;
  final double dailyGoal;
  final List<WaterEntry> history;
  final Function(double) onAddWater;
  final Function(WaterEntry) onAddDrinkEntry;
  final VoidCallback onReset;

  const HomeScreen({
    Key? key,
    required this.currentWater,
    required this.dailyGoal,
    required this.history,
    required this.onAddWater,
    required this.onAddDrinkEntry,
    required this.onReset,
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress = widget.currentWater / widget.dailyGoal;
    if (progress > 1.0) progress = 1.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // App Header
              _buildAppHeader(),
              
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
      ),
    );
  }

  Widget _buildAppHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WaterMate',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue[900],
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Your personal hydration tracker 💧',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.blue[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue[400]!, Colors.blue[700]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              Icons.water_drop,
              color: Colors.white,
              size: 28,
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
          colors: [Colors.blue[50]!, Colors.lightBlue[50]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: Colors.blue.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.blue[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lightbulb_outlined,
              color: Colors.blue[700],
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
                    color: Colors.blue[900],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _getDailyTip(),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.blue[800],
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
          'Quick Add — Water Only',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.blue[800],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(
              color: Colors.blue.withOpacity(0.1),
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
            color: Colors.blue[800],
          ),
        ),
      ],
    );
  }

  Widget _buildMainAddButton() {
    return Column(
      children: [
        Text(
          'Add Drink',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.blue[800],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 140,
          height: 140,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Multiple ripple animations
              ...List.generate(3, (index) {
                return AnimatedBuilder(
                  animation: _rippleAnimation,
                  builder: (context, child) {
                    return Container(
                      width: 100 + (_rippleAnimation.value * 40) - (index * 15),
                      height: 100 + (_rippleAnimation.value * 40) - (index * 15),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.08 - (index * 0.02)),
                        shape: BoxShape.circle,
                      ),
                    );
                  },
                );
              }),
              
              // Main button with scale animation
              AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue[500]!, Colors.lightBlue[700]!],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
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
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            width: 100,
                            height: 100,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.add,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}