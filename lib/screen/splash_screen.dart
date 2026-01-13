import 'package:flutter/material.dart';
import 'package:mini_taskhub/core/theme.dart';
import 'package:mini_taskhub/provider/auth_provider.dart';
import 'package:mini_taskhub/screen/auth_screen.dart';
import 'package:mini_taskhub/screen/dashboard_screen.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<double> _slideAnim;
  late Animation<Offset> _buttonSlideAnim;

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeInOut),
    );

    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );

    _slideAnim = Tween<double>(begin: 30, end: 0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOut),
      ),
    );

    _buttonSlideAnim =
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animController,
            curve: const Interval(0.6, 1.0, curve: Curves.easeOutBack),
          ),
        );

    _animController.forward();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await context.read<AuthProvider>().initialize();

    // Wait for 5 seconds (5000 milliseconds)
    await Future.delayed(const Duration(milliseconds: 5000));

    if (!mounted) return;

    final isLoggedIn = context.read<AuthProvider>().isLoggedIn;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) =>
            isLoggedIn ? const DashboardScreen() : const AuthScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Widget _buildDeskIllustration() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Main person/desk container
        Container(
          width: 200,
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withOpacity(0.05),
                Colors.white.withOpacity(0.02),
              ],
            ),
            border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Desktop surface
              Positioned(
                bottom: 50,
                left: 20,
                right: 20,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.cardColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Person (simple representation)
              Positioned(
                bottom: 54,
                left: 70,
                child: Container(
                  width: 60,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),

              // Task icons floating around
              _buildTaskIcon(Icons.check_circle, const Offset(40, 80), 0.0),
              _buildTaskIcon(Icons.schedule, const Offset(140, 60), 0.3),
              _buildTaskIcon(Icons.star, const Offset(60, 30), 0.6),
              _buildTaskIcon(Icons.flag, const Offset(130, 100), 0.9),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTaskIcon(IconData icon, Offset position, double delay) {
    return AnimatedPositioned(
      duration: Duration(milliseconds: (800 + delay * 300).round()),
      curve: Curves.easeInOut,
      left: position.dx,
      top: position.dy,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withOpacity(0.9),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.3),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Icon(icon, size: 14, color: Colors.black),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F172A), AppTheme.backgroundColor],
            stops: [0.0, 0.7],
          ),
        ),
        child: AnimatedBuilder(
          animation: _animController,
          builder: (context, child) {
            return Stack(
              children: [
                // Main content
                Center(
                  child: Transform.translate(
                    offset: Offset(0, _slideAnim.value),
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: ScaleTransition(
                        scale: _scaleAnim,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Illustration with Hero tag
                            Hero(
                              tag: 'app-logo',
                              child: _buildDeskIllustration(),
                            ),

                            const SizedBox(height: 32),

                            // App name with yellow accent
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Mini',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayMedium
                                        ?.copyWith(
                                          color: AppTheme.textPrimary,
                                          letterSpacing: -0.5,
                                        ),
                                  ),
                                  TextSpan(
                                    text: 'TaskHub',
                                    style: Theme.of(context)
                                        .textTheme
                                        .displayMedium
                                        ?.copyWith(
                                          color: AppTheme.primaryColor,
                                          letterSpacing: -0.5,
                                        ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Tagline
                            AnimatedOpacity(
                              duration: const Duration(milliseconds: 500),
                              opacity: _animController.value > 0.5 ? 1 : 0,
                              child: Text(
                                'Manage your tasks smartly',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w400,
                                      color: AppTheme.textSecondary,
                                      letterSpacing: 0.3,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // CTA Button at bottom
                Positioned(
                  bottom: 60,
                  left: 24,
                  right: 24,
                  child: SlideTransition(
                    position: _buttonSlideAnim,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 300),
                      opacity: _animController.value > 0.7 ? 1 : 0,
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryColor,
                              AppTheme.primaryColor.withOpacity(0.8),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primaryColor.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(28),
                            onTap: () {
                              // Navigation already handled by _initializeApp
                            },
                            highlightColor: Colors.black.withOpacity(0.1),
                            splashColor: Colors.black.withOpacity(0.2),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Let\'s Start',
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black,
                                          letterSpacing: 0.5,
                                        ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: Colors.black.withOpacity(0.8),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Loading indicator (appears during transition)
                if (_animController.value > 0.9)
                  Positioned(
                    bottom: 24,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(
                            AppTheme.textSecondary.withOpacity(0.5),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Countdown timer (optional - shows 5 second countdown)
                Positioned(
                  top: 60,
                  right: 24,
                  child: TweenAnimationBuilder(
                    duration: const Duration(seconds: 5),
                    tween: Tween<double>(begin: 5, end: 0),
                    builder: (context, value, child) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${value.ceil()}s',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
