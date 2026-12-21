import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Signature launch screen where the 3D HostelCart logo scales up smoothly,
/// three participant/item orbs converge into the cart to illustrate shared
/// shopping in the app's navy/cobalt/mint palette, and transitions smoothly
/// into Onboarding.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _convergeProgress;
  late final Animation<double> _ringPulse;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;

  bool _navigated = false;

  static const _navy = Color(0xFF102B46);
  static const _cobalt = Color(0xFF2E6FF2);
  static const _mint = Color(0xFF22C58B);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _logoScale = Tween<double>(begin: 0.35, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.42, curve: Curves.easeOutBack),
      ),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.22, curve: Curves.easeOut),
      ),
    );
    _convergeProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.72, curve: Curves.easeInOutCubic),
    );
    _ringPulse = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 0.92, curve: Curves.easeOutCubic),
    );
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.42, 0.78, curve: Curves.easeOut),
      ),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.28), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.42, 0.80, curve: Curves.easeOutCubic),
          ),
        );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_navigated && mounted) {
        _navigated = true;
        context.go('/login');
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0A1929) : Colors.white;
    final titleColor = isDark ? Colors.white : _navy;
    final subColor = isDark ? Colors.white70 : const Color(0xFF536374);

    return Scaffold(
      backgroundColor: bgColor,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final converge = _convergeProgress.value;
          final orbOpacity = (converge < 0.82)
              ? (converge * 3.0).clamp(0.0, 1.0)
              : ((1.0 - converge) * 5.5).clamp(0.0, 1.0);
          final ring = _ringPulse.value;

          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 240,
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Soft ambient brand aura behind the cart
                      Container(
                        width: 150 + (ring * 52),
                        height: 150 + (ring * 52),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              _cobalt.withValues(alpha: isDark ? 0.22 : 0.13),
                              _mint.withValues(alpha: isDark ? 0.10 : 0.05),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      // Expanding merge pulse ring when participant orbs join
                      if (ring > 0.01)
                        Opacity(
                          opacity: (1.0 - ring).clamp(0.0, 1.0) * 0.65,
                          child: Container(
                            width: 112 + (ring * 108),
                            height: 112 + (ring * 108),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Color.lerp(_cobalt, _mint, ring)!,
                                width: 2.5 * (1.0 - ring * 0.5),
                              ),
                            ),
                          ),
                        ),
                      // Converging participant/item orbs (cart-sharing cue)
                      _ConvergingOrb(
                        angle: math.pi * 1.15,
                        startRadius: 102,
                        progress: converge,
                        opacity: orbOpacity,
                        color: _cobalt,
                        icon: Icons.person_outline,
                      ),
                      _ConvergingOrb(
                        angle: math.pi * -0.15,
                        startRadius: 104,
                        progress: converge,
                        opacity: orbOpacity,
                        color: _mint,
                        icon: Icons.shopping_bag_outlined,
                      ),
                      _ConvergingOrb(
                        angle: math.pi * -0.62,
                        startRadius: 96,
                        progress: converge,
                        opacity: orbOpacity,
                        color: _navy,
                        icon: Icons.group_outlined,
                      ),
                      // Main 3D HostelCart logo scaling up from small to bold
                      Opacity(
                        opacity: _logoOpacity.value,
                        child: Transform.scale(
                          scale: _logoScale.value,
                          child: Container(
                            width: 122,
                            height: 122,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(32),
                              boxShadow: [
                                BoxShadow(
                                  color: _cobalt.withValues(alpha: 0.16),
                                  blurRadius: 28,
                                  offset: const Offset(0, 12),
                                ),
                                BoxShadow(
                                  color: _navy.withValues(alpha: 0.08),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/images/logo_3d_mark.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SlideTransition(
                  position: _textSlide,
                  child: Opacity(
                    opacity: _textOpacity.value,
                    child: Column(
                      children: [
                        Text(
                          'HostelCart',
                          style: theme.textTheme.headlineLarge?.copyWith(
                            color: titleColor,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Shop Together. Save Together.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: subColor,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                // Minimal slim capsule progress sweep
                SizedBox(
                  width: 120,
                  height: 4,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Stack(
                      children: [
                        Container(
                          color: isDark
                              ? Colors.white12
                              : const Color(0xFFE6EDF5),
                        ),
                        FractionallySizedBox(
                          widthFactor: _controller.value.clamp(0.05, 1.0),
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [_cobalt, _mint],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ConvergingOrb extends StatelessWidget {
  const _ConvergingOrb({
    required this.angle,
    required this.startRadius,
    required this.progress,
    required this.opacity,
    required this.color,
    required this.icon,
  });

  final double angle;
  final double startRadius;
  final double progress;
  final double opacity;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final radius = startRadius * (1.0 - progress);
    final swirl = angle + (progress * 0.55);
    final dx = math.cos(swirl) * radius;
    final dy = math.sin(swirl) * radius;
    final scale = (0.75 + (1.0 - progress) * 0.35).clamp(0.3, 1.1);

    return Transform.translate(
      offset: Offset(dx, dy),
      child: Opacity(
        opacity: opacity,
        child: Transform.scale(
          scale: scale,
          child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.32),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, size: 17, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
