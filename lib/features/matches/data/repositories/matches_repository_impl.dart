import 'package:dio/dio.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/football_match.dart';
import '../../domain/repositories/matches_repository.dart';
import '../datasources/matches_remote_data_source.dart';

class MatchesRepositoryImpl implements MatchesRepository {
  MatchesRepositoryImpl(this._remote);

  final MatchesRemoteDataSource _remote;

  @override
  Future<List<FootballMatch>> getMatchesByDate(DateTime date) {
    return _guard('partidos del ${date.toIso8601String()}', () async {
      // La API trabaja con fechas UTC. El día local del dispositivo
      // (p. ej. Ecuador, UTC-5) puede abarcar dos días UTC, así que se pide
      // una ventana más amplia y se filtra por la hora local exacta.
      final startLocal = DateTime(date.year, date.month, date.day);
      final endLocal = DateTime(date.year, date.month, date.day + 1);
      final startUtc = startLocal.toUtc();
      final endUtc = endLocal.toUtc();

      final matches = await _remote.getMatchesBetween(
        DateTime.utc(startUtc.year, startUtc.month, startUtc.day),
        DateTime.utc(endUtc.year, endUtc.month, endUtc.day + 1),
      );

      final ofDay =
          matches
              .where(
                (m) =>
                    !m.kickoffUtc.isBefore(startUtc) &&
                    m.kickoffUtc.isBefore(endUtc),
              )
              .toList()
            ..sort((a, b) => a.kickoffUtc.compareTo(b.kickoffUtc));
      AppLogger.info('${ofDay.length} partidos para $startLocal');
      return ofDay;
    });
  }

  @override
  Future<FootballMatch> getMatchDetail(int matchId) {
    return _guard(
      'detalle del partido $matchId',
      () => _remote.getMatchById(matchId),
    );
  }

  /// Convierte cualquier fallo en [AppException] y lo registra en consola.
  Future<T> _guard<T>(String what, Future<T> Function() action) async {
    try {
      return await action();
    } on DioException catch (e, st) {
      final appError = mapDioException(e);
      AppLogger.error(
        'Fallo al obtener $what -> ${appError.technicalSummary}: '
        '${appError.technicalDetail ?? appError.message}',
        error: e,
        stackTrace: st,
      );
      throw appError;
    } on FormatException catch (e, st) {
      AppLogger.error(
        'Respuesta inválida al obtener $what',
        error: e,
        stackTrace: st,
      );
      throw AppException(
        type: AppErrorType.invalidResponse,
        message: 'El servidor devolvió datos con un formato inesperado.',
        technicalDetail: e.message,
      );
    } on TypeError catch (e, st) {
      AppLogger.error(
        'Respuesta inválida al obtener $what',
        error: e,
        stackTrace: st,
      );
      throw AppException(
        type: AppErrorType.invalidResponse,
        message: 'El servidor devolvió datos con un formato inesperado.',
        technicalDetail: e.toString(),
      );
    }
  }
}
