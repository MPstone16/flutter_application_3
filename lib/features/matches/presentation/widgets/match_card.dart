import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/neo_theme.dart';
import '../../../../core/widgets/neo_card.dart';
import '../../domain/entities/football_match.dart';
import '../utils/match_formatters.dart';
import 'team_badge.dart';

/// Tarjeta de un partido en la lista del Home.
class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.match, required this.onTap});

  final FootballMatch match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final time = MatchFormatters.time(match.kickoffLocal);
    return NeoCard(
      onTap: onTap,
      semanticLabel:
          '${match.homeTeam.name} ${MatchFormatters.score(match)} '
          '${match.awayTeam.name}, $time',
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _TeamColumn(team: match.homeTeam)),
          const SizedBox(width: 6),
          _ScoreColumn(match: match, time: time),
          const SizedBox(width: 6),
          Expanded(child: _TeamColumn(team: match.awayTeam)),
        ],
      ),
    );
  }
}

class _TeamColumn extends StatelessWidget {
  const _TeamColumn({required this.team});

  final Team team;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TeamBadge(team: team),
        const SizedBox(height: 8),
        Text(
          team.shortName,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: NeoText.label(13, weight: 700),
        ),
      ],
    );
  }
}

class _ScoreColumn extends StatelessWidget {
  const _ScoreColumn({required this.match, required this.time});

  final FootballMatch match;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ScoreBox(match: match),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.schedule, size: 15, color: NeoColors.ink),
            const SizedBox(width: 3),
            Text(time, style: NeoText.label(14, weight: 700)),
          ],
        ),
        const SizedBox(height: 5),
        StatusTag(status: match.status),
      ],
    );
  }
}

/// Marcador o "vs" dentro de una caja de alto contraste.
class ScoreBox extends StatelessWidget {
  const ScoreBox({super.key, required this.match, this.large = false});

  final FootballMatch match;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final hasScore = match.hasScore;
    return Container(
      constraints: BoxConstraints(minWidth: large ? 120 : 78),
      padding: EdgeInsets.symmetric(
        horizontal: large ? 18 : 10,
        vertical: large ? 10 : 6,
      ),
      decoration: BoxDecoration(
        color: hasScore ? NeoColors.yellowCard : NeoColors.ink,
        border: Border.all(color: NeoColors.ink, width: NeoSizes.border),
        borderRadius: BorderRadius.circular(NeoSizes.radius),
      ),
      child: Text(
        MatchFormatters.score(match),
        textAlign: TextAlign.center,
        style: NeoText.heading(
          large ? 40 : 22,
          color: hasScore ? NeoColors.ink : NeoColors.yellowCard,
        ),
      ),
    );
  }
}

class StatusTag extends StatelessWidget {
  const StatusTag({super.key, required this.status});

  final MatchStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      _ when status.isLive => (NeoColors.redCard, NeoColors.ink),
      MatchStatus.finished => (NeoColors.ink, NeoColors.white),
      MatchStatus.postponed ||
      MatchStatus.suspended ||
      MatchStatus.cancelled => (NeoColors.orange, NeoColors.ink),
      _ => (NeoColors.white, NeoColors.ink),
    };
    return NeoTag(
      text: MatchFormatters.status(status),
      color: bg,
      textColor: fg,
      fontSize: 10,
    );
  }
}
