import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/neo_theme.dart';
import '../../domain/entities/football_match.dart';

/// Escudo del equipo. Muestra el escudo remoto si es PNG y, si no hay
/// o falla la carga, una placa con la abreviatura (TLA) del equipo.
class TeamBadge extends StatelessWidget {
  const TeamBadge({
    super.key,
    required this.team,
    this.size = 46,
    this.showCrest = false,
  });

  final Team team;
  final double size;
  final bool showCrest;

  static const _palette = [
    NeoColors.sky,
    NeoColors.pink,
    NeoColors.orange,
    NeoColors.violet,
    NeoColors.yellowCard,
    NeoColors.pitch,
  ];

  @override
  Widget build(BuildContext context) {
    final fallback = _tlaPlate();
    final crest = team.crestUrl;
    final canShowCrest =
        showCrest && crest != null && !crest.toLowerCase().endsWith('.svg');

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: canShowCrest ? NeoColors.white : _color,
        border: Border.all(color: NeoColors.ink, width: NeoSizes.border),
        borderRadius: BorderRadius.circular(NeoSizes.radius),
        boxShadow: const [
          BoxShadow(color: NeoColors.ink, offset: Offset(3, 3)),
        ],
      ),
      padding: canShowCrest ? EdgeInsets.all(size * 0.12) : EdgeInsets.zero,
      child: canShowCrest
          ? Image.network(
              crest,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => fallback,
            )
          : fallback,
    );
  }

  Color get _color => _palette[team.id.abs() % _palette.length];

  Widget _tlaPlate() => ColoredBox(
    color: _color,
    child: Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Text(team.tla, style: NeoText.heading(size * 0.3)),
        ),
      ),
    ),
  );
}
