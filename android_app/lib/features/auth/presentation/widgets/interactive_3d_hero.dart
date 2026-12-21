import 'package:material_ui/material_ui.dart';

/// Displays a bespoke 3D clay-and-glass illustration with a subtle idle float
/// and interactive finger-drag 3D perspective tilt that springs back cleanly.
class Interactive3DHero extends StatefulWidget {
  const Interactive3DHero({
    required this.assetPath,
    this.size = 185,
    super.key,
  });

  final String assetPath;
  final double size;

  @override
  State<Interactive3DHero> createState() => _Interactive3DHeroState();
}

class _Interactive3DHeroState extends State<Interactive3DHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  Offset _tilt = Offset.zero;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _tilt = Offset(
        (_tilt.dx + details.delta.dx * 0.008).clamp(-0.28, 0.28),
        (_tilt.dy + details.delta.dy * 0.008).clamp(-0.24, 0.24),
      );
    });
  }

  void _onPanEnd(DragEndDetails _) {
    setState(() => _tilt = Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      onTap: () => setState(() => _tilt = Offset.zero),
      child: AnimatedBuilder(
        animation: _floatController,
        builder: (context, child) {
          final dy =
              (CurvedAnimation(
                    parent: _floatController,
                    curve: Curves.easeInOut,
                  ).value -
                  0.5) *
              10;
          return Transform.translate(
            offset: Offset(0, dy),
            child: TweenAnimationBuilder<Offset>(
              tween: Tween(begin: Offset.zero, end: _tilt),
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              builder: (context, currentTilt, inner) {
                final matrix = Matrix4.identity()
                  ..setEntry(3, 2, 0.0016)
                  ..rotateX(-currentTilt.dy)
                  ..rotateY(currentTilt.dx);
                return Transform(
                  alignment: Alignment.center,
                  transform: matrix,
                  child: inner,
                );
              },
              child: child,
            ),
          );
        },
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(isDark ? 28 : 0),
            child: Image.asset(widget.assetPath, fit: BoxFit.contain),
          ),
        ),
      ),
    );
  }
}
