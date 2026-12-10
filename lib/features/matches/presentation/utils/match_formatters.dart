import 'package:intl/intl.dart';

import '../../domain/entities/football_match.dart';

/// Formatos de fecha/hora en español, siempre en la hora local del dispositivo.
abstract final class MatchFormatters {
  static String time(DateTime local) => DateFormat.Hm('es').format(local);

  static String weekday(DateTime local) =>
      DateFormat.EEEE('es').format(local).toUpperCase();

  static String longDate(DateTime local) =>
      DateFormat("d 'de' MMMM 'de' y", 'es').format(local);

  static String fullDate(DateTime local) {
    final text = DateFormat("EEEE, d 'de' MMMM 'de' y", 'es').format(local);
    return text[0].toUpperCase() + text.substring(1);
  }

  static String shortMonth(DateTime local) =>
      DateFormat.MMM('es').format(local).replaceAll('.', '').toUpperCase();

  /// Desfase horario del dispositivo, p. ej. "UTC-05:00".
  static String utcOffset(DateTime local) {
    final offset = local.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final abs = offset.abs();
    final h = abs.inHours.toString().padLeft(2, '0');
    final m = (abs.inMinutes % 60).toString().padLeft(2, '0');
    return 'UTC$sign$h:$m';
  }

  static String score(FootballMatch match) =>
      match.hasScore ? '${match.homeScore} - ${match.awayScore}' : 'vs';

  static String status(MatchStatus status) => switch (status) {
    MatchStatus.scheduled || MatchStatus.timed => 'Programado',
    MatchStatus.inPlay => 'En vivo',
    MatchStatus.paused => 'Descanso',
    MatchStatus.finished => 'Final',
    MatchStatus.postponed => 'Aplazado',
    MatchStatus.suspended => 'Suspendido',
    MatchStatus.cancelled => 'Cancelado',
    MatchStatus.awarded => 'Adjudicado',
    MatchStatus.unknown => 'Sin estado',
  };

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
