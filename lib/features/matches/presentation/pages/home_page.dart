import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/neo_theme.dart';
import '../../../../core/widgets/dot_grid_background.dart';
import '../../../../core/widgets/neo_card.dart';
import '../../../../core/widgets/neo_states.dart';
import '../../domain/entities/football_match.dart';
import '../../domain/usecases/get_match_detail.dart';
import '../../domain/usecases/get_matches_by_date.dart';
import '../utils/match_formatters.dart';
import '../widgets/date_selector_card.dart';
import '../widgets/league_header.dart';
import '../widgets/match_card.dart';
import 'match_detail_page.dart';

const kNoMatchesMessage = 'No hay partidos programados en esta fecha';

/// Rango permitido del DatePicker alrededor de la fecha actual.
const kDateRangeDays = 30;

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.getMatchesByDate,
    required this.getMatchDetail,
    this.clock = DateTime.now,
  });

  final GetMatchesByDate getMatchesByDate;
  final GetMatchDetail getMatchDetail;

  /// Reloj inyectable (para pruebas).
  final DateTime Function() clock;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late DateTime _selectedDate;
  late Future<List<FootballMatch>> _matchesFuture;

  DateTime get _today {
    final now = widget.clock();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    // H01: al cargar el Home se consultan los partidos de la fecha actual.
    _selectedDate = _today;
    _matchesFuture = widget.getMatchesByDate(_selectedDate);
  }

  void _load(DateTime date) {
    setState(() {
      _selectedDate = date;
      _matchesFuture = widget.getMatchesByDate(date);
    });
  }

  Future<void> _pickDate() async {
    final today = _today;
    final picked = await showDatePicker(
      context: context,
      // H02 E3: la fecha actual aparece preseleccionada y el rango es ±30 días.
      initialDate: today,
      currentDate: today,
      firstDate: DateTime(today.year, today.month, today.day - kDateRangeDays),
      lastDate: DateTime(today.year, today.month, today.day + kDateRangeDays),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      locale: const Locale('es'),
      helpText: 'ELIGE UNA FECHA',
      cancelText: 'CANCELAR',
      confirmText: 'VER PARTIDOS',
    );
    // H02 E4: si se cancela, se conserva la fecha y la lista actuales.
    if (picked == null || !mounted) return;
    _load(picked);
  }

  void _openDetail(FootballMatch match) {
    // H03: navegación con Navigator.push; el estado del Home se conserva.
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MatchDetailPage(
          matchId: match.id,
          getMatchDetail: widget.getMatchDetail,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DotGridBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: _Brand(),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 21, 6),
                child: DateSelectorCard(
                  date: _selectedDate,
                  isToday: MatchFormatters.isSameDay(_selectedDate, _today),
                  onTap: _pickDate,
                ),
              ),
              Expanded(
                child: FutureBuilder<List<FootballMatch>>(
                  future: _matchesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const NeoLoading();
                    }
                    if (snapshot.hasError) {
                      return NeoErrorState(
                        error: snapshot.error,
                        onRetry: () => _load(_selectedDate),
                      );
                    }
                    final matches = snapshot.data ?? const [];
                    if (matches.isEmpty) {
                      return const NeoEmptyState(message: kNoMatchesMessage);
                    }
                    return _MatchesList(matches: matches, onTap: _openDetail);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('FÚTBOL', style: NeoText.heading(36)),
        const SizedBox(width: 8),
        Transform.rotate(
          angle: -0.07,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: NeoColors.pitch,
              border: Border.all(color: NeoColors.ink, width: NeoSizes.border),
              boxShadow: const [
                BoxShadow(color: NeoColors.ink, offset: Offset(4, 4)),
              ],
            ),
            child: Text('HOY', style: NeoText.heading(30)),
          ),
        ),
        const Spacer(),
        const Icon(Icons.sports_soccer, size: 34, color: NeoColors.ink),
      ],
    );
  }
}

class _MatchesList extends StatelessWidget {
  const _MatchesList({required this.matches, required this.onTap});

  final List<FootballMatch> matches;
  final ValueChanged<FootballMatch> onTap;

  @override
  Widget build(BuildContext context) {
    // H01: agrupar por liga conservando el orden cronológico.
    final groups = <int, List<FootballMatch>>{};
    for (final m in matches) {
      groups.putIfAbsent(m.competition.id, () => []).add(m);
    }

    final items = <Widget>[
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: NeoTag(
            text:
                '${matches.length} partidos · ${groups.length} '
                '${groups.length == 1 ? 'liga' : 'ligas'} · hora local',
            color: NeoColors.white,
          ),
        ),
      ),
    ];
    for (final group in groups.values) {
      items.add(const SizedBox(height: 14));
      items.add(
        LeagueHeader(
          competition: group.first.competition,
          matchCount: group.length,
        ),
      );
      for (final m in group) {
        items.add(const SizedBox(height: 12));
        items.add(MatchCard(match: m, onTap: () => onTap(m)));
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 21, 28),
      children: items,
    );
  }
}
