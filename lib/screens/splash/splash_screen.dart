import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../services/database_service.dart';
import '../auth/login_screen.dart';
import '../dashboard/dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ── Animation Controllers ──────────────────────────────────────────────────
  late final AnimationController _logoCtrl;
  late final AnimationController _titleCtrl;
  late final AnimationController _taglineCtrl;
  late final AnimationController _pillsCtrl;
  late final AnimationController _progressCtrl;
  late final AnimationController _circleCtrl;
  late final AnimationController _exitCtrl;

  // ── Animations ─────────────────────────────────────────────────────────────
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<Offset> _logoSlide;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _pillsOpacity;
  late final Animation<double> _progressValue;
  late final Animation<double> _exitOpacity;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

    // ── Logo Controller ───────────────────────────────────────────────────────
    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _logoScale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.15)
          .chain(CurveTween(curve: Curves.easeOut)), weight: 70),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0)
          .chain(CurveTween(curve: Curves.easeIn)), weight: 30),
    ]).animate(_logoCtrl);
    _logoOpacity = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _logoCtrl,
            curve: const Interval(0, 0.5, curve: Curves.easeIn)));
    _logoSlide = Tween(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.easeOutCubic));

    // ── Title Controller ──────────────────────────────────────────────────────
    _titleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _titleOpacity = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _titleCtrl, curve: Curves.easeIn));
    _titleSlide = Tween(begin: const Offset(0, 0.4), end: Offset.zero)
        .animate(CurvedAnimation(parent: _titleCtrl, curve: Curves.easeOutCubic));

    // ── Tagline Controller ────────────────────────────────────────────────────
    _taglineCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _taglineOpacity = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _taglineCtrl, curve: Curves.easeIn));

    // ── Pills Controller ──────────────────────────────────────────────────────
    _pillsCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _pillsOpacity = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _pillsCtrl, curve: Curves.easeIn));

    // ── Progress Controller ───────────────────────────────────────────────────
    _progressCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800));
    _progressValue = CurvedAnimation(
        parent: _progressCtrl, curve: Curves.easeInOutCubic);

    // ── Circle pulse Controller ───────────────────────────────────────────────
    _circleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);

    // ── Exit Controller ───────────────────────────────────────────────────────
    _exitCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _exitOpacity = Tween(begin: 1.0, end: 0.0)
        .animate(CurvedAnimation(parent: _exitCtrl, curve: Curves.easeIn));

    _runSequence();
  }

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _logoCtrl.forward();

    await Future.delayed(const Duration(milliseconds: 600));
    _titleCtrl.forward();

    await Future.delayed(const Duration(milliseconds: 400));
    _taglineCtrl.forward();

    await Future.delayed(const Duration(milliseconds: 300));
    _pillsCtrl.forward();

    await Future.delayed(const Duration(milliseconds: 200));
    _progressCtrl.forward();

    await Future.delayed(const Duration(milliseconds: 2200));

    // Exit animation
    await _exitCtrl.forward();

    if (mounted) {
      final user = await DatabaseService().getUser();
      if (user != null) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => DashboardScreen(user: user),
            transitionsBuilder: (_, anim, __, child) => FadeTransition(
              opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      } else {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const LoginScreen(),
            transitionsBuilder: (_, anim, __, child) => FadeTransition(
              opacity: anim, child: child),
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _titleCtrl.dispose();
    _taglineCtrl.dispose();
    _pillsCtrl.dispose();
    _progressCtrl.dispose();
    _circleCtrl.dispose();
    _exitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _exitOpacity,
        builder: (_, __) => Opacity(
          opacity: _exitOpacity.value,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF001F1F),
                  Color(0xFF003535),
                  Color(0xFF006A6A),
                  Color(0xFF009090),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.0, 0.3, 0.7, 1.0],
              ),
            ),
            child: Stack(
              children: [
                // ── Decorative background circles ──────────────────────────
                AnimatedBuilder(
                  animation: _circleCtrl,
                  builder: (_, __) {
                    final pulse = _circleCtrl.value;
                    return Stack(
                      children: [
                        // Top-right large circle
                        Positioned(
                          top: -size.width * 0.2,
                          right: -size.width * 0.15,
                          child: _GlowCircle(
                            size: size.width * 0.75,
                            color: AppTheme.accent.withOpacity(0.07 + pulse * 0.03),
                          ),
                        ),
                        // Bottom-left circle
                        Positioned(
                          bottom: -size.width * 0.3,
                          left: -size.width * 0.2,
                          child: _GlowCircle(
                            size: size.width * 0.9,
                            color: AppTheme.primaryLight.withOpacity(0.06 + pulse * 0.02),
                          ),
                        ),
                        // Center subtle circle
                        Positioned(
                          top: size.height * 0.3,
                          left: size.width * 0.1,
                          child: _GlowCircle(
                            size: size.width * 0.5,
                            color: Colors.white.withOpacity(0.02 + pulse * 0.015),
                          ),
                        ),
                        // Small accent circles
                        Positioned(
                          top: size.height * 0.15,
                          left: size.width * 0.08,
                          child: _GlowCircle(
                            size: 60,
                            color: AppTheme.accent.withOpacity(0.12),
                          ),
                        ),
                        Positioned(
                          bottom: size.height * 0.25,
                          right: size.width * 0.1,
                          child: _GlowCircle(
                            size: 40,
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                // ── Grid dot pattern overlay ──────────────────────────────
                Positioned.fill(
                  child: CustomPaint(painter: _DotGridPainter()),
                ),

                // ── Main content ──────────────────────────────────────────
                SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Spacer(flex: 3),

                      // ── Logo ──────────────────────────────────────────
                      AnimatedBuilder(
                        animation: _logoCtrl,
                        builder: (_, __) => FadeTransition(
                          opacity: _logoOpacity,
                          child: SlideTransition(
                            position: _logoSlide,
                            child: ScaleTransition(
                              scale: _logoScale,
                              child: _LogoWidget(),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ── App name ──────────────────────────────────────
                      AnimatedBuilder(
                        animation: _titleCtrl,
                        builder: (_, __) => FadeTransition(
                          opacity: _titleOpacity,
                          child: SlideTransition(
                            position: _titleSlide,
                            child: Column(
                              children: [
                                ShaderMask(
                                  shaderCallback: (bounds) =>
                                      const LinearGradient(
                                    colors: [Colors.white, Color(0xFFB2DFDB)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(bounds),
                                  child: Text(
                                    'OncoCura',
                                    style: GoogleFonts.nunito(
                                      fontSize: 46,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      letterSpacing: -1.5,
                                      height: 1,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                FadeTransition(
                                  opacity: _taglineOpacity,
                                  child: Text(
                                    'Clinical Management for Oncology',
                                    style: GoogleFonts.nunito(
                                      fontSize: 14,
                                      color: Colors.white.withOpacity(0.65),
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ── Feature Pills ─────────────────────────────────
                      AnimatedBuilder(
                        animation: _pillsCtrl,
                        builder: (_, __) => FadeTransition(
                          opacity: _pillsOpacity,
                          child: _FeaturePills(),
                        ),
                      ),

                      const Spacer(flex: 3),

                      // ── Progress & Branding ───────────────────────────
                      Padding(
                        padding: const EdgeInsets.fromLTRB(40, 0, 40, 32),
                        child: Column(
                          children: [
                            AnimatedBuilder(
                              animation: _progressCtrl,
                              builder: (_, __) => Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Loading clinical data...',
                                        style: GoogleFonts.nunito(
                                          fontSize: 11,
                                          color: Colors.white.withOpacity(0.5),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${(_progressValue.value * 100).toInt()}%',
                                        style: GoogleFonts.nunito(
                                          fontSize: 11,
                                          color: AppTheme.accent.withOpacity(0.8),
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: _progressValue.value,
                                      backgroundColor:
                                          Colors.white.withOpacity(0.1),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                              AppTheme.accent),
                                      minHeight: 4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 4, height: 4,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'by Medixcel',
                                  style: GoogleFonts.nunito(
                                    fontSize: 13,
                                    color: Colors.white.withOpacity(0.45),
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 4, height: 4,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.accent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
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

// ─── Logo Widget ──────────────────────────────────────────────────────────────

class _LogoWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow ring
        Container(
          width: 120, height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppTheme.accent.withOpacity(0.2), width: 1),
          ),
        ),
        // Mid ring
        Container(
          width: 100, height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppTheme.accent.withOpacity(0.3), width: 1.5),
          ),
        ),
        // Inner logo box
        Container(
          width: 84, height: 84,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              colors: [Color(0xFF00AEAE), Color(0xFF006A6A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.accent.withOpacity(0.5),
                blurRadius: 30,
                spreadRadius: 2,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
            border: Border.all(
              color: Colors.white.withOpacity(0.2), width: 1.5),
          ),
          child: const Center(
            child: Text('🧬', style: TextStyle(fontSize: 40)),
          ),
        ),
      ],
    );
  }
}

// ─── Feature Pills ────────────────────────────────────────────────────────────

class _FeaturePills extends StatelessWidget {
  final List<_Pill> _pills = const [
    _Pill('🩺', 'OPD Workflow'),
    _Pill('💊', 'Prescriptions'),
    _Pill('📊', 'Vitals Tracking'),
    _Pill('🎙️', 'Voice to Text'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Row 1
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PillWidget(pill: _pills[0]),
            const SizedBox(width: 8),
            _PillWidget(pill: _pills[1]),
          ],
        ),
        const SizedBox(height: 8),
        // Row 2
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PillWidget(pill: _pills[2]),
            const SizedBox(width: 8),
            _PillWidget(pill: _pills[3]),
          ],
        ),
      ],
    );
  }
}

class _Pill {
  final String icon;
  final String label;
  const _Pill(this.icon, this.label);
}

class _PillWidget extends StatelessWidget {
  final _Pill pill;
  const _PillWidget({required this.pill});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(pill.icon, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(
            pill.label,
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Glow Circle ──────────────────────────────────────────────────────────────

class _GlowCircle extends StatelessWidget {
  final double size;
  final Color color;
  const _GlowCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

// ─── Dot Grid Painter ─────────────────────────────────────────────────────────

class _DotGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..style = PaintingStyle.fill;

    const spacing = 28.0;
    const dotRadius = 1.2;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
