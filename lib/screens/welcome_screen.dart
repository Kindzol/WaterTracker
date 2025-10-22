import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class WelcomeScreen extends StatelessWidget {
  final VoidCallback onGetStarted;

  const WelcomeScreen({Key? key, required this.onGetStarted, required bool isDarkMode}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            bool isDesktop = constraints.maxWidth > 600;
            double horizontalPadding = isDesktop ? 40.0 : 24.0;
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isDesktop ? 800 : double.infinity),
                child: Padding(
                  padding: EdgeInsets.all(horizontalPadding),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Spacer at top
                      const SizedBox(height: 20),

                      // Main Content
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Logo Container
                            Container(
                              width: isDesktop ? 180 : 140,
                              height: isDesktop ? 180 : 140,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.blue[100]!, Colors.lightBlue[100]!],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.blue.withOpacity(0.2),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(25),
                                child: Image.asset(
                                  'assets/images/logo2.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),

                            const SizedBox(height: 32),

                            // App Name
                            Text(
                              'WaterMate',
                              style: GoogleFonts.poppins(
                                fontSize: isDesktop ? 52 : 42,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[900],
                                letterSpacing: -1.5,
                              ),
                            ),

                            const SizedBox(height: 8),

                            // Tagline
                            Text(
                              'Your personal hydration tracker',
                              style: GoogleFonts.poppins(
                                fontSize: isDesktop ? 18 : 16,
                                color: Colors.blue[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),

                            const SizedBox(height: 40),

                            // Feature Highlights in a compact card
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 0),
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
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      _buildMiniFeature(
                                        icon: Icons.water_drop_outlined,
                                        label: 'Track',
                                        isDesktop: isDesktop,
                                      ),
                                      _buildMiniFeature(
                                        icon: Icons.insights_outlined,
                                        label: 'Analyze',
                                        isDesktop: isDesktop,
                                      ),
                                      _buildMiniFeature(
                                        icon: Icons.health_and_safety_outlined,
                                        label: 'Improve',
                                        isDesktop: isDesktop,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Stay hydrated and achieve your daily water goals with smart tracking',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: isDesktop ? 16 : 14,
                                      color: Colors.blue[800],
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Bottom Section with Button
                      Column(
                        children: [
                          // Get Started Button
                          Container(
                            width: double.infinity,
                            height: isDesktop ? 70 : 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                onGetStarted();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue[600],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Get Started',
                                    style: GoogleFonts.poppins(
                                      fontSize: isDesktop ? 20 : 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Footer Text
                          Text(
                            'Start your hydration journey today',
                            style: GoogleFonts.poppins(
                              fontSize: isDesktop ? 16 : 14,
                              color: Colors.blue[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),

                          const SizedBox(height: 10),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMiniFeature({
    required IconData icon,
    required String label,
    required bool isDesktop,
  }) {
    return Column(
      children: [
        Container(
          width: isDesktop ? 60 : 50,
          height: isDesktop ? 60 : 50,
          decoration: BoxDecoration(
            color: Colors.blue[100],
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: Colors.blue[700],
            size: isDesktop ? 28 : 24,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: isDesktop ? 14 : 12,
            fontWeight: FontWeight.w600,
            color: Colors.blue[800],
          ),
        ),
      ],
    );
  }
}