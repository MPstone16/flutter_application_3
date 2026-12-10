import 'package:flutter_application_3/app.dart';
import 'package:flutter_application_3/core/errors/app_exception.dart';
import 'package:flutter_application_3/features/matches/data/models/match_model.dart';
import 'package:flutter_application_3/features/matches/domain/entities/football_match.dart';
import 'package:flutter_application_3/features/matches/domain/repositories/matches_repository.dart';
import 'package:flutter_application_3/features/matches/domain/usecases/get_match_detail.dart';
import 'package:flutter_application_3/features/matches/domain/usecases/get_matches_by_date.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

final _today = DateTime(2026, 12, 10, 9);

const _laLiga = Competition(
  id: 2014,
  name: 'Primera Division',
  code: 'PD',
  countryName: 'Spain',
);
const _ucl = Competition(
  id: 2001,
  name: 'UEFA Champions League',
  code: 'CL',
  countryName: 'Europe',
);

Team _team(int id, String name, String tla) =>
    Team(id: id, name: name, shortName: name, tla: tla);

final _finished = FootballMatch(
  id: 1,
  kickoffUtc: DateTime.utc(2026, 12, 10, 15),
  status: MatchStatus.finished,
  competition: _laLiga,
  homeTeam: _team(86, 'Real Madrid', 'RMA'),
  awayTeam: _team(81, 'Barcelona', 'FCB'),
  homeScore: 2,
  awayScore: 1,
  matchday: 16,
  venue: 'Santiago Bernabéu',
);

final _upcomingCup = FootballMatch(
  id: 2,
  kickoffUtc: DateTime.utc(2026, 12, 10, 20),
  status: MatchStatus.timed,
  competition: _ucl,
  homeTeam: _team(5, 'Bayern', 'FCB'),
  awayTeam: _team(65, 'Man City', 'MCI'),
);

class FakeRepository implements MatchesRepository {
  FakeRepository({this.byDate = const {}, this.error});

  final Map<DateTime, List<FootballMatch>> byDate;
  final AppException? error;
  final requestedDates = <DateTime>[];
  int detailCalls = 0;

  @override
  Future<List<FootballMatch>> getMatchesByDate(DateTime date) async {
    requestedDates.add(date);
    if (error != null) throw error!;
    return byDate[date] ?? const [];
  }

  @override
  Future<FootballMatch> getMatchDetail(int matchId) async {
    detailCalls++;
    return [_finished, _upcomingCup].firstWhere((m) => m.id == matchId);
  }
}

Widget _app(FakeRepository repo) => FutbolHoyApp(
  getMatchesByDate: GetMatchesByDate(repo),
  getMatchDetail: GetMatchDetail(repo),
  clock: () => _today,
);

void main() {
  setUpAll(() => initializeDateFormatting('es'));

  final todayKey = DateTime(2026, 12, 10);

  testWidgets('H01: muestra los partidos de hoy agrupados por liga', (
    tester,
  ) async {
    final repo = FakeRepository(
      byDate: {
        todayKey: [_finished, _upcomingCup],
      },
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(repo.requestedDates, [todayKey]);
    expect(find.text('PRIMERA DIVISION'), findsOneWidget);
    expect(find.text('UEFA CHAMPIONS LEAGUE'), findsOneWidget);
    expect(find.text('2 - 1'), findsOneWidget);
    expect(find.text('vs'), findsOneWidget);
  });

  testWidgets('H01/H02: sin partidos muestra el mensaje exacto', (
    tester,
  ) async {
    await tester.pumpWidget(_app(FakeRepository()));
    await tester.pumpAndSettle();

    expect(
      find.text('No hay partidos programados en esta fecha'),
      findsOneWidget,
    );
  });

  testWidgets('H01: error muestra mensaje, tipo y código HTTP', (tester) async {
    final repo = FakeRepository(
      error: const AppException(
        type: AppErrorType.rateLimit,
        message: 'Se superó el límite de consultas.',
        statusCode: 429,
      ),
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    expect(find.text('Se superó el límite de consultas.'), findsOneWidget);
    expect(find.text('Tipo: RATE_LIMIT'), findsOneWidget);
    expect(find.text('Código HTTP: 429'), findsOneWidget);
  });

  testWidgets('H02: cancelar el DatePicker conserva la fecha y la lista', (
    tester,
  ) async {
    final repo = FakeRepository(
      byDate: {
        todayKey: [_finished],
      },
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_calendar));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CANCELAR'));
    await tester.pumpAndSettle();

    expect(repo.requestedDates, [todayKey]);
    expect(find.text('2 - 1'), findsOneWidget);
  });

  testWidgets('H02: elegir otra fecha consulta de nuevo la API', (
    tester,
  ) async {
    final repo = FakeRepository(
      byDate: {
        todayKey: [_finished],
      },
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.edit_calendar));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.tap(find.text('VER PARTIDOS'));
    await tester.pumpAndSettle();

    expect(repo.requestedDates.last, DateTime(2026, 12, 15));
    expect(
      find.text('No hay partidos programados en esta fecha'),
      findsOneWidget,
    );
  });

  testWidgets('H03: detalle sin jornada la omite y al volver conserva Home', (
    tester,
  ) async {
    final repo = FakeRepository(
      byDate: {
        todayKey: [_finished, _upcomingCup],
      },
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Man City'));
    await tester.pumpAndSettle();

    expect(repo.detailCalls, 1);
    expect(find.text('DETALLE DEL PARTIDO'), findsOneWidget);
    expect(find.text('Europe'), findsOneWidget);
    expect(find.text('JORNADA'), findsNothing);
    expect(find.text('ESTADIO'), findsNothing);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(repo.requestedDates, [todayKey]);
    expect(find.text('2 - 1'), findsOneWidget);
  });

  testWidgets('H03: detalle con jornada y estadio', (tester) async {
    final repo = FakeRepository(
      byDate: {
        todayKey: [_finished],
      },
    );
    await tester.pumpWidget(_app(repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Barcelona'));
    await tester.pumpAndSettle();

    expect(find.text('JORNADA'), findsOneWidget);
    expect(find.text('16'), findsOneWidget);
    expect(find.text('Santiago Bernabéu'), findsOneWidget);
    expect(find.text('Spain'), findsOneWidget);
  });

  test('MatchModel.fromJson interpreta la respuesta v4', () {
    final m = MatchModel.fromJson({
      'id': 99,
      'utcDate': '2026-12-11T01:00:00Z',
      'status': 'TIMED',
      'matchday': null,
      'stage': 'LAST_16',
      'area': {'name': 'Europe'},
      'competition': {'id': 2001, 'name': 'UEFA Champions League'},
      'homeTeam': {'id': 1, 'name': 'A FC', 'shortName': 'A', 'tla': 'AFC'},
      'awayTeam': {'id': 2, 'name': null},
      'score': {
        'fullTime': {'home': null, 'away': null},
      },
    });
    expect(m.matchday, isNull);
    expect(m.hasScore, isFalse);
    expect(m.awayTeam.name, 'Por definir');
    expect(m.competition.countryName, 'Europe');
    expect(m.kickoffUtc, DateTime.utc(2026, 12, 11, 1));
  });
}
