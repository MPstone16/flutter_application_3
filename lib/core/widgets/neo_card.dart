import 'package:material_ui/material_ui.dart';

import '../theme/neo_theme.dart';

/// Caja neobrutalista: borde negro grueso y sombra dura sin desenfoque.
/// Si recibe [onTap], al presionarla se "hunde" sobre su sombra.
class NeoCard extends StatefulWidget {
  const NeoCard({
    super.key,
    required this.child,
    this.color = NeoColors.white,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.shadow = NeoSizes.shadow,
    this.semanticLabel,
  });

  final Widget child;
  final Color color;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double shadow;
  final String? semanticLabel;

  @override
  State<NeoCard> createState() => _NeoCardState();
}

class _NeoCardState extends State<NeoCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final shift = _pressed ? widget.shadow : 0.0;
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 90),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(shift, shift, 0),
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.color,
        border: Border.all(color: NeoColors.ink, width: NeoSizes.border),
        borderRadius: BorderRadius.circular(NeoSizes.radius),
        boxShadow: [
          BoxShadow(
            color: NeoColors.ink,
            offset: Offset(widget.shadow - shift, widget.shadow - shift),
          ),
        ],
      ),
      child: widget.child,
    );

    if (widget.onTap == null) return box;

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: box,
      ),
    );
  }
}

/// Botón neobrutalista con ícono y texto en mayúsculas.
class NeoButton extends StatelessWidget {
  const NeoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = NeoColors.yellowCard,
    this.expand = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final Color color;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: color,
      onTap: onPressed,
      shadow: 4,
      semanticLabel: label,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: NeoColors.ink, size: 20),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label.toUpperCase(),
              overflow: TextOverflow.ellipsis,
              style: NeoText.label(14, weight: 700, letterSpacing: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Etiqueta tipo "sticker", opcionalmente inclinada.
class NeoTag extends StatelessWidget {
  const NeoTag({
    super.key,
    required this.text,
    this.color = NeoColors.yellowCard,
    this.textColor = NeoColors.ink,
    this.angle = 0,
    this.fontSize = 11,
  });

  final String text;
  final Color color;
  final Color textColor;
  final double angle;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: NeoColors.ink, width: 2),
          borderRadius: BorderRadius.circular(2),
        ),
        child: Text(
          text.toUpperCase(),
          style: NeoText.label(
            fontSize,
            weight: 700,
            color: textColor,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
