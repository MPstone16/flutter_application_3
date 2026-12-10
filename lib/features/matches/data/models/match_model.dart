import '../../domain/entities/football_match.dart';

/// Modelo de datos: convierte el JSON de football-data.org (v4) en entidades.
/// Lanza [FormatException] si faltan campos imprescindibles.
class MatchModel extends FootballMatch {
  const MatchModel({
    required super.id,
    required super.kickoffUtc,
    required super.status,
    required super.competition,
    required super.homeTeam,
    required super.awayTeam,
    super.homeScore,
    super.awayScore,
    super.matchday,
    super.stage,
    super.venue,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final utcDate = json['utcDate'];
    if (id is! int || utcDate is! String) {
      throw FormatException('Partido sin "id" o "utcDate" válidos: $json');
    }
    final kickoff = DateTime.tryParse(utcDate);
    if (kickoff == null) {
      throw FormatException('Fecha "utcDate" inválida: $utcDate');
    }

    final fullTime = _map(_map(json['score'])['fullTime']);
    final venue = json['venue'];

    return MatchModel(
      id: id,
      kickoffUtc: kickoff.toUtc(),
      status: _parseStatus(json['status']),
      competition: _parseCompetition(
        _map(json['competition']),
        _map(json['area']),
      ),
      homeTeam: _parseTeam(_map(json['homeTeam'])),
      awayTeam: _parseTeam(_map(json['awayTeam'])),
      homeScore: _int(fullTime['home']),
      awayScore: _int(fullTime['away']),
      matchday: _int(json['matchday']),
      stage: json['stage'] as String?,
      venue: venue is String && venue.trim().isNotEmpty ? venue.trim() : null,
    );
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic> ? value : const {};

  static int? _int(Object? value) => value is num ? value.toInt() : null;

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static Team _parseTeam(Map<String, dynamic> json) {
    final name = _text(json['name']) ?? 'Por definir';
    final shortName = _text(json['shortName']) ?? name;
    return Team(
      id: _int(json['id']) ?? 0,
      name: name,
      shortName: shortName,
      tla:
          _text(json['tla']) ??
          shortName
              .replaceAll(RegExp(r'[^A-Za-zÀ-ÿ]'), '')
              .padRight(3, '?')
              .substring(0, 3)
              .toUpperCase(),
      crestUrl: _text(json['crest']),
    );
  }

  static Competition _parseCompetition(
    Map<String, dynamic> json,
    Map<String, dynamic> area,
  ) {
    final name = _text(json['name']) ?? 'Competición';
    return Competition(
      id: _int(json['id']) ?? name.hashCode,
      name: name,
      code: _text(json['code']) ?? '',
      countryName: _text(area['name']) ?? '—',
      emblemUrl: _text(json['emblem']),
    );
  }

  static MatchStatus _parseStatus(Object? raw) => switch (raw) {
    'SCHEDULED' => MatchStatus.scheduled,
    'TIMED' => MatchStatus.timed,
    'IN_PLAY' || 'LIVE' => MatchStatus.inPlay,
    'PAUSED' => MatchStatus.paused,
    'FINISHED' => MatchStatus.finished,
    'POSTPONED' => MatchStatus.postponed,
    'SUSPENDED' => MatchStatus.suspended,
    'CANCELLED' || 'CANCELED' => MatchStatus.cancelled,
    'AWARDED' => MatchStatus.awarded,
    _ => MatchStatus.unknown,
  };
}
