import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/neo_theme.dart';
import '../../../../core/widgets/dot_grid_background.dart';
import '../../../../core/widgets/neo_card.dart';
import '../../../../core/widgets/neo_states.dart';
import '../../domain/entities/football_match.dart';
import '../../domain/usecases/get_match_detail.dart';
import '../utils/match_formatters.dart';
import '../widgets/match_card.dart';
import '../widgets/team_badge.dart';

/// H03: detalle de un partido consultado por su `id`.
class MatchDetailPage extends StatefulWidget {
  const MatchDetailPage({
    super.key,
    required this.matchId,
    required this.getMatchDetail,
  });

  final int matchId;
  final GetMatchDetail getMatchDetail;

  @override
  State<MatchDetailPage> createState() => _MatchDetailPageState();
}

class _MatchDetailPageState extends State<MatchDetailPage> {
  late Future<FootballMatch> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.getMatchDetail(widget.matchId);
  }

  void _retry() =>
      setState(() => _future = widget.getMatchDetail(widget.matchId));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: NeoColors.yellowCard,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 66,
        shape: const Border(
          bottom: BorderSide(color: NeoColors.ink, width: NeoSizes.border),
        ),
        leadingWidth: 72,
        leading: Padding(
          padding: const EdgeInsets.only(left: 14, top: 10, bottom: 14),
          child: NeoCard(
            color: NeoColors.white,
            shadow: 3,
            padding: EdgeInsets.zero,
            semanticLabel: 'Volver',
            onTap: () => Navigator.maybePop(context),
            child: const Center(
              child: Icon(Icons.arrow_back, color: NeoColors.ink),
            ),
          ),
        ),
        title: Text('DETALLE DEL PARTIDO', style: NeoText.heading(18)),
      ),
      body: DotGridBackground(
        child: FutureBuilder<FootballMatch>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const NeoLoading(message: 'Cargando partido');
            }
            if (snapshot.hasError) {
              return NeoErrorState(error: snapshot.error, onRetry: _retry);
            }
            return _DetailContent(match: snapshot.data!);
          },
        ),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.match});

  final FootballMatch match;

  @override
  Widget build(BuildContext context) {
    final local = match.kickoffLocal;

    // Solo se agregan las filas con datos: sin jornada o estadio no quedan
    // espacios vacíos (H03 E4).
    final rows = <_InfoRow>[
      _InfoRow(Icons.emoji_events, 'Liga', match.competition.name),
      _InfoRow(Icons.public, 'País', match.competition.countryName),
      if (match.matchday != null)
        _InfoRow(Icons.format_list_numbered, 'Jornada', '${match.matchday}'),
      if (match.venue != null) _InfoRow(Icons.stadium, 'Estadio', match.venue!),
      _InfoRow(Icons.calendar_month, 'Fecha', MatchFormatters.fullDate(local)),
      _InfoRow(
        Icons.schedule,
        'Hora local',
        '${MatchFormatters.time(local)}  (${MatchFormatters.utcOffset(local)})',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 21, 32),
      children: [
        _Scoreboard(match: match),
        const SizedBox(height: 22),
        NeoCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 0,
                    thickness: 2,
                    color: NeoColors.ink,
                  ),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Scoreboard extends StatelessWidget {
  const _Scoreboard({required this.match});

  final FootballMatch match;

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: NeoColors.pitch,
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 18),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  match.competition.name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NeoText.label(12, weight: 700, letterSpacing: 1.2),
                ),
              ),
              StatusTag(status: match.status),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _BigTeam(team: match.homeTeam, side: 'Local')),
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: ScoreBox(match: match, large: true),
              ),
              Expanded(
                child: _BigTeam(team: match.awayTeam, side: 'Visitante'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BigTeam extends StatelessWidget {
  const _BigTeam({required this.team, required this.side});

  final Team team;
  final String side;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TeamBadge(team: team, size: 68, showCrest: true),
        const SizedBox(height: 10),
        Text(
          team.name,
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: NeoText.heading(14),
        ),
        const SizedBox(height: 6),
        NeoTag(text: side, color: NeoColors.white, fontSize: 9),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: NeoColors.yellowCard,
              border: Border.all(color: NeoColors.ink, width: 2),
              borderRadius: BorderRadius.circular(NeoSizes.radius),
            ),
            child: Icon(icon, size: 18, color: NeoColors.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: NeoText.label(
                    11,
                    weight: 700,
                    letterSpacing: 1.4,
                    color: NeoColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(value, style: NeoText.label(16, weight: 700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
