/// Entidades de dominio del feature de partidos (sin dependencias de Flutter
/// ni de la API).
library;

class Team {
  const Team({
    required this.id,
    required this.name,
    required this.shortName,
    required this.tla,
    this.crestUrl,
  });

  final int id;
  final String name;
  final String shortName;

  /// Abreviatura de tres letras (p. ej. "RMA").
  final String tla;
  final String? crestUrl;
}

class Competition {
  const Competition({
    required this.id,
    required this.name,
    required this.code,
    required this.countryName,
    this.emblemUrl,
  });

  final int id;
  final String name;
  final String code;

  /// País o región de la liga (área en football-data.org).
  final String countryName;
  final String? emblemUrl;
}

enum MatchStatus {
  scheduled,
  timed,
  inPlay,
  paused,
  finished,
  postponed,
  suspended,
  cancelled,
  awarded,
  unknown;

  bool get notStarted =>
      this == scheduled || this == timed || this == postponed || this == cancelled;

  bool get isLive => this == inPlay || this == paused;
}

class FootballMatch {
  const FootballMatch({
    required this.id,
    required this.kickoffUtc,
    required this.status,
    required this.competition,
    required this.homeTeam,
    required this.awayTeam,
    this.homeScore,
    this.awayScore,
    this.matchday,
    this.stage,
    this.venue,
  });

  final int id;
  final DateTime kickoffUtc;
  final MatchStatus status;
  final Competition competition;
  final Team homeTeam;
  final Team awayTeam;
  final int? homeScore;
  final int? awayScore;

  /// Jornada; `null` en fases sin jornadas (p. ej. eliminatorias de copa).
  final int? matchday;
  final String? stage;
  final String? venue;

  /// Hora de inicio en la zona horaria local del dispositivo.
  DateTime get kickoffLocal => kickoffUtc.toLocal();

  /// Hay marcador que mostrar (si no, la UI muestra "vs").
  bool get hasScore =>
      !status.notStarted && homeScore != null && awayScore != null;
}
