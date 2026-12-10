import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/neo_theme.dart';
import '../../../../core/widgets/neo_card.dart';
import '../utils/match_formatters.dart';

/// Tarjeta con la fecha consultada; al tocarla se abre el DatePicker.
class DateSelectorCard extends StatelessWidget {
  const DateSelectorCard({
    super.key,
    required this.date,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: NeoColors.yellowCard,
      onTap: onTap,
      semanticLabel:
          'Fecha consultada ${MatchFormatters.fullDate(date)}. Toca para cambiarla',
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          // "Hoja de calendario"
          Container(
            width: 62,
            decoration: BoxDecoration(
              color: NeoColors.white,
              border: Border.all(color: NeoColors.ink, width: NeoSizes.border),
              borderRadius: BorderRadius.circular(NeoSizes.radius),
            ),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  color: NeoColors.redCard,
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    MatchFormatters.shortMonth(date),
                    textAlign: TextAlign.center,
                    style: NeoText.label(11, weight: 700, letterSpacing: 1),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text('${date.day}', style: NeoText.heading(26)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        MatchFormatters.weekday(date),
                        overflow: TextOverflow.ellipsis,
                        style: NeoText.heading(18),
                      ),
                    ),
                    if (isToday) ...[
                      const SizedBox(width: 8),
                      const NeoTag(
                        text: 'Hoy',
                        color: NeoColors.pitch,
                        angle: -0.06,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  MatchFormatters.longDate(date),
                  style: NeoText.label(13, weight: 600),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: NeoColors.ink,
              borderRadius: BorderRadius.circular(NeoSizes.radius),
            ),
            child: const Icon(
              Icons.edit_calendar,
              color: NeoColors.yellowCard,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
