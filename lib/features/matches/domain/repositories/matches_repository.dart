import '../entities/football_match.dart';

/// Contrato del repositorio de partidos.
/// Las implementaciones lanzan `AppException` ante cualquier fallo.
abstract interface class MatchesRepository {
  /// Partidos cuya hora de inicio (hora local del dispositivo) cae en [date].
  Future<List<FootballMatch>> getMatchesByDate(DateTime date);

  /// Detalle completo de un partido.
  Future<FootballMatch> getMatchDetail(int matchId);
}
