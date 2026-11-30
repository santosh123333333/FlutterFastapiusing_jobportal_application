
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'customer/customer_home_screen.dart';
import 'provider/dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {

  late AnimationController _gearController;
  late AnimationController _toolsController;
  late AnimationController _textController;
  late AnimationController _glowController;
  late AnimationController _backgroundController;
  late AnimationController _carController;

  int _messageIndex = 0;
  Timer? _messageTimer;

  final List<String> _messages = [
    'Finding opportunities for you...',
    'Connecting skilled people...',
    'Discovering new possibilities...',
    'Building your future...',
    'Your skills, your success...',
  ];

  @override
  void initState() {
    super.initState();

    // Rotating gear
    _gearController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();

    // Floating tools and humans
    _toolsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    // Text animation
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    // Glowing effect
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // Background particles
    _backgroundController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    // Moving car
    _carController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // Changing loading messages
    _messageTimer = Timer.periodic(
      const Duration(milliseconds: 1800),
      (timer) {
        if (!mounted) return;

        setState(() {
          _messageIndex =
              (_messageIndex + 1) % _messages.length;
        });
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLogin();
    });
  }

  // Authentication - minimum 5 seconds
  Future<void> _checkLogin() async {
    try {
      await Future.wait([
        context.read<AuthProvider>().checkLogin(),
        Future.delayed(const Duration(seconds: 5)),
      ]);

      if (!mounted) return;

      final loggedIn =
          context.read<AuthProvider>().isLoggedIn;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => loggedIn
              ? const DashboardScreen()
              : const CustomerHomeScreen(),
        ),
      );
    } catch (e) {
      debugPrint('Authentication error: $e');

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const CustomerHomeScreen(),
        ),
      );
    }
  }

  // Floating tools
  Widget _animatedTool(
    IconData icon,
    double phase,
  ) {
    return AnimatedBuilder(
      animation: _toolsController,
      builder: (context, child) {
        final angle =
            _toolsController.value * 2 * math.pi + phase;

        return Transform.translate(
          offset: Offset(
            math.sin(angle) * 8,
            -math.sin(angle).abs() * 15,
          ),
          child: Transform.rotate(
            angle: math.sin(angle) * 0.2,
            child: child,
          ),
        );
      },
      child: Icon(
        icon,
        size: 38,
        color: Colors.orangeAccent,
      ),
    );
  }

  // Floating human workers
  Widget _animatedWorker(
    IconData icon,
    double phase,
  ) {
    return AnimatedBuilder(
      animation: _toolsController,
      builder: (context, child) {
        final value =
            _toolsController.value * 2 * math.pi + phase;

        return Transform.translate(
          offset: Offset(
            math.sin(value) * 5,
            math.sin(value).abs() * -12,
          ),
          child: Transform.rotate(
            angle: math.sin(value) * 0.06,
            child: child,
          ),
        );
      },
      child: Icon(
        icon,
        size: 42,
        color: Colors.lightBlueAccent,
      ),
    );
  }

  // Running car
  Widget _animatedCar() {
    return AnimatedBuilder(
      animation: _carController,
      builder: (context, child) {
        final width = MediaQuery.of(context).size.width;

        final position =
            -65 + _carController.value * (width + 130);

        return Positioned(
          left: position,
          bottom: 5,
          child: Transform.translate(
            offset: Offset(
              0,
              math.sin(
                _carController.value * math.pi * 12,
              ).abs() * -2,
            ),
            child: child,
          ),
        );
      },
      child: const Icon(
        Icons.directions_car,
        size: 48,
        color: Colors.orangeAccent,
      ),
    );
  }

  // Animated small captions
  Widget _animatedCaption(String text) {
    return AnimatedBuilder(
      animation: _textController,
      builder: (context, child) {
        return Opacity(
          opacity: 0.65 + _textController.value * 0.35,
          child: Transform.translate(
            offset: Offset(
              0,
              math.sin(_textController.value * math.pi) * -4,
            ),
            child: child,
          ),
        );
      },
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 13,
          height: 1.6,
          color: Colors.white70,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _messageTimer?.cancel();

    _gearController.dispose();
    _toolsController.dispose();
    _textController.dispose();
    _glowController.dispose();
    _backgroundController.dispose();
    _carController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF050D1B),
              Color(0xFF102B4A),
              Color(0xFF071321),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [

            // FLOATING PARTICLES
            Positioned.fill(
              child: CustomPaint(
                painter: _FloatingParticlesPainter(
                  _backgroundController,
                ),
              ),
            ),

            // FLOATING MOUNTAINS
            Positioned.fill(
              child: CustomPaint(
                painter: _FloatingMountainsPainter(
                  _backgroundController,
                ),
              ),
            ),

            // MAIN CONTENT
            SafeArea(
              child: AnimatedBuilder(
                animation: _glowController,
                builder: (context, child) {
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 15,
                            ),
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [

                                const SizedBox(height: 10),

                                // WELCOME CAPTION
                                FadeTransition(
                                  opacity: _textController,
                                  child: const Text(
                                    'WELCOME TO ROJGAR',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 3,
                                      color: Colors.lightBlueAccent,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 15),

                                // MAIN SLOGAN
                                ScaleTransition(
                                  scale: Tween<double>(
                                    begin: 0.96,
                                    end: 1.0,
                                  ).animate(
                                    CurvedAnimation(
                                      parent: _textController,
                                      curve: Curves.easeInOut,
                                    ),
                                  ),
                                  child: const Text(
                                    'Find Your Skills.\nBuild Your Future.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 27,
                                      fontWeight: FontWeight.bold,
                                      height: 1.4,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 12),

                                _animatedCaption(
                                  'Discover jobs, connect with skilled people\nand grow your career.',
                                ),

                                const SizedBox(height: 30),

                                // ROTATING GEAR
                                AnimatedBuilder(
                                  animation: _gearController,
                                  builder: (context, child) {
                                    return Transform.rotate(
                                      angle: _gearController.value *
                                          2 * math.pi,
                                      child: child,
                                    );
                                  },
                                  child: Container(
                                    width: 150,
                                    height: 150,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withOpacity(0.05),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.blueAccent
                                              .withOpacity(
                                            0.15 +
                                                _glowController.value * 0.3,
                                          ),
                                          blurRadius: 40,
                                          spreadRadius: 10,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.settings,
                                      size: 110,
                                      color: Colors.lightBlueAccent,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 25),

                                // FLOATING CONSTRUCTION TOOLS
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    _animatedTool(Icons.build, 0),
                                    const SizedBox(width: 30),
                                    _animatedTool(Icons.handyman, 2),
                                    const SizedBox(width: 30),
                                    _animatedTool(Icons.construction, 4),
                                  ],
                                ),

                                const SizedBox(height: 25),

                                // FLOATING HUMAN WORKERS
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    _animatedWorker(
                                      Icons.engineering,
                                      0,
                                    ),
                                    const SizedBox(width: 30),
                                    _animatedWorker(
                                      Icons.person,
                                      2,
                                    ),
                                    const SizedBox(width: 30),
                                    _animatedWorker(
                                      Icons.groups,
                                      4,
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 20),

                                // ANIMATED CAR
                                SizedBox(
                                  width: double.infinity,
                                  height: 55,
                                  child: ClipRect(
                                    child: Stack(
                                      children: [
                                        Positioned(
                                          bottom: 5,
                                          left: 0,
                                          right: 0,
                                          child: Container(
                                            height: 2,
                                            color: Colors.white24,
                                          ),
                                        ),
                                        _animatedCar(),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 15),

                                // ROJGAR BRANDING
                                FadeTransition(
                                  opacity: _textController,
                                  child: const Text(
                                    'ROJGAR',
                                    style: TextStyle(
                                      fontSize: 40,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 7,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 10),

                                const Text(
                                  'SKILL FINDER',
                                  style: TextStyle(
                                    fontSize: 15,
                                    letterSpacing: 4,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.lightBlueAccent,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                _animatedCaption(
                                  'Connecting Skills with Opportunities',
                                ),

                                const SizedBox(height: 25),

                                // LOADING BAR
                                const SizedBox(
                                  width: 170,
                                  child: LinearProgressIndicator(
                                    minHeight: 4,
                                    backgroundColor: Colors.white12,
                                    color: Colors.lightBlueAccent,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(20),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 18),

                                // CHANGING LOADING MESSAGE
                                AnimatedSwitcher(
                                  duration: const Duration(
                                    milliseconds: 500,
                                  ),
                                  transitionBuilder:
                                      (child, animation) {
                                    return FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(0, 0.4),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    );
                                  },
                                  child: Text(
                                    _messages[_messageIndex],
                                    key: ValueKey(_messageIndex),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      letterSpacing: 1,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 25),

                                // FOOTER
                                const Padding(
                                  padding: EdgeInsets.only(
                                    bottom: 10,
                                  ),
                                  child: Text(
                                    'YOUR SKILLS. YOUR FUTURE.',
                                    style: TextStyle(
                                      fontSize: 10,
                                      letterSpacing: 2,
                                      color: Colors.white54,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


// =====================================================
// FLOATING PARTICLES
// =====================================================

class _Particle {
  final double x;
  final double y;
  final double radius;
  final double speed;
  final double phase;

  const _Particle(
    this.x,
    this.y,
    this.radius,
    this.speed,
    this.phase,
  );
}

class _FloatingParticlesPainter extends CustomPainter {
  final Animation<double> animation;

  late final List<_Particle> particles;

  _FloatingParticlesPainter(this.animation)
      : super(repaint: animation) {
    final random = math.Random(42);

    particles = List.generate(
      45,
      (index) => _Particle(
        random.nextDouble(),
        random.nextDouble(),
        1 + random.nextDouble() * 2,
        0.3 + random.nextDouble() * 0.8,
        random.nextDouble() * math.pi * 2,
      ),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final progress = animation.value;

    for (final particle in particles) {
      final x = (
        particle.x +
        math.sin(
          progress * math.pi * 2 + particle.phase,
        ) * 0.025
      ) * size.width;

      final y = (
        particle.y -
        progress * particle.speed +
        1
      ) % 1 * size.height;

      final opacity = 0.2 +
          0.65 *
              (0.5 +
                  0.5 *
                      math.sin(
                        progress * math.pi * 2 +
                            particle.phase,
                      ));

      final paint = Paint()
        ..color = Colors.lightBlueAccent.withOpacity(opacity)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          3,
        );

      canvas.drawCircle(
        Offset(x, y),
        particle.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _FloatingParticlesPainter oldDelegate,
  ) => false;
}


// =====================================================
// FLOATING MOUNTAINS
// =====================================================

class _FloatingMountainsPainter extends CustomPainter {
  final Animation<double> animation;

  _FloatingMountainsPainter(this.animation)
      : super(repaint: animation);

  void drawMountain(
    Canvas canvas,
    Size size,
    double base,
    double floating,
    Color color,
    List<Offset> peaks,
  ) {
    final path = Path();

    path.moveTo(0, size.height * base);

    for (final point in peaks) {
      path.lineTo(
        size.width * point.dx,
        size.height * (point.dy + floating),
      );
    }

    path.lineTo(size.width, size.height * base);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(
      path,
      Paint()..color = color,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final progress = animation.value * math.pi * 2;

    final float1 = math.sin(progress) * 0.008;
    final float2 = math.sin(progress + 1.5) * 0.012;
    final float3 = math.sin(progress + 3) * 0.015;

    // Distant mountains
    drawMountain(
      canvas,
      size,
      0.82,
      float1,
      const Color(0xFF142D4E),
      [
        const Offset(0.0, 0.72),
        const Offset(0.17, 0.49),
        const Offset(0.31, 0.70),
        const Offset(0.52, 0.53),
        const Offset(0.70, 0.73),
        const Offset(0.88, 0.50),
        const Offset(1.0, 0.70),
      ],
    );

    // Middle mountains
    drawMountain(
      canvas,
      size,
      0.89,
      float2,
      const Color(0xFF0D2440),
      [
        const Offset(0.0, 0.81),
        const Offset(0.20, 0.65),
        const Offset(0.40, 0.82),
        const Offset(0.65, 0.64),
        const Offset(0.82, 0.82),
        const Offset(1.0, 0.67),
      ],
    );

    // Front mountains
    drawMountain(
      canvas,
      size,
      0.95,
      float3,
      const Color(0xFF08182B),
      [
        const Offset(0.0, 0.90),
        const Offset(0.25, 0.78),
        const Offset(0.48, 0.92),
        const Offset(0.72, 0.79),
        const Offset(1.0, 0.91),
      ],
    );

    // Glowing horizon
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.lightBlueAccent.withOpacity(0.12),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(
            size.width * 0.5,
            size.height * 0.82,
          ),
          radius: size.width * 0.5,
        ),
      );

    canvas.drawRect(
      Rect.fromLTWH(
        0,
        size.height * 0.65,
        size.width,
        size.height * 0.35,
      ),
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(
    covariant _FloatingMountainsPainter oldDelegate,
  ) => false;
}
