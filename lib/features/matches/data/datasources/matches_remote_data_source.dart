import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../models/match_model.dart';

/// Acceso a football-data.org (v4) mediante Dio.
abstract interface class MatchesRemoteDataSource {
  /// GET /matches?dateFrom=..&dateTo=.. (fechas UTC, formato yyyy-MM-dd).
  Future<List<MatchModel>> getMatchesBetween(DateTime from, DateTime to);

  /// GET /matches/{id}
  Future<MatchModel> getMatchById(int id);
}

class MatchesRemoteDataSourceImpl implements MatchesRemoteDataSource {
  MatchesRemoteDataSourceImpl(this._dio);

  final Dio _dio;
  static final _apiDate = DateFormat('yyyy-MM-dd');

  @override
  Future<List<MatchModel>> getMatchesBetween(DateTime from, DateTime to) async {
    final response = await _dio.get<Object?>(
      '/matches',
      queryParameters: {
        'dateFrom': _apiDate.format(from),
        'dateTo': _apiDate.format(to),
      },
    );

    final data = response.data;
    if (data is! Map<String, dynamic> || data['matches'] is! List) {
      throw const FormatException(
        'La respuesta de /matches no contiene la lista "matches".',
      );
    }
    return (data['matches'] as List)
        .whereType<Map<String, dynamic>>()
        .map(MatchModel.fromJson)
        .toList();
  }

  @override
  Future<MatchModel> getMatchById(int id) async {
    final response = await _dio.get<Object?>('/matches/$id');
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('La respuesta de /matches/{id} no es JSON.');
    }
    // v4 devuelve el partido en la raíz; v2 lo envolvía en "match".
    final match = data['match'] is Map<String, dynamic>
        ? data['match'] as Map<String, dynamic>
        : data;
    return MatchModel.fromJson(match);
  }
}
