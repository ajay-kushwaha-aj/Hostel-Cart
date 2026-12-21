import 'package:material_ui/material_ui.dart';

/// Displays the tightly-cropped, transparent 3D HostelCart logo mark inside
/// a crisp pure-white rounded badge so it looks bold and sharp in both Light
/// and Dark modes.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    this.size = 40,
    this.padding = 4,
    this.borderRadius = 12,
    this.showBorder = true,
    super.key,
  });

  final double size;
  final double padding;
  final double borderRadius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final borderColor = Theme.of(context).colorScheme.outlineVariant;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadius),
        border: showBorder ? Border.all(color: borderColor, width: 1) : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x10102B46),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Image.asset('assets/images/logo_3d_mark.png', fit: BoxFit.contain),
    );
  }
}
