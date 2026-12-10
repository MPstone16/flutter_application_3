import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/neo_theme.dart';
import '../../../../core/widgets/neo_card.dart';
import '../../domain/entities/football_match.dart';

/// Cabecera de cada grupo de partidos (una por liga).
class LeagueHeader extends StatelessWidget {
  const LeagueHeader({
    super.key,
    required this.competition,
    required this.matchCount,
  });

  final Competition competition;
  final int matchCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: NeoColors.accentFor(competition.id),
        border: Border.all(color: NeoColors.ink, width: NeoSizes.border),
        borderRadius: BorderRadius.circular(NeoSizes.radius),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  competition.name.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: NeoText.heading(16),
                ),
                const SizedBox(height: 2),
                Text(
                  competition.countryName,
                  style: NeoText.label(12, weight: 600),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          NeoTag(
            text: '$matchCount ${matchCount == 1 ? 'partido' : 'partidos'}',
            color: NeoColors.white,
            angle: 0.04,
          ),
        ],
      ),
    );
  }
}
