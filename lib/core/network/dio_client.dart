import 'package:dio/dio.dart';

import '../config/env.dart';
import '../errors/app_exception.dart';
import '../utils/app_logger.dart';

/// Crea el cliente HTTP configurado para football-data.org.
/// La API key viaja en el header `X-Auth-Token`.
Dio createFootballDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: Env.footballBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 10),
      responseType: ResponseType.json,
      headers: {'X-Auth-Token': Env.footballApiKey},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        if (!Env.hasFootballApiKey) {
          return handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.cancel,
              error: const AppException(
                type: AppErrorType.missingApiKey,
                message:
                    'La app no tiene configurada la API key de football-data.org.',
                technicalDetail:
                    'Ejecuta con --dart-define-from-file=env.json '
                    '(ver env.example.json).',
              ),
            ),
          );
        }
        AppLogger.info('GET ${options.uri}');
        return handler.next(options);
      },
    ),
  );

  return dio;
}

/// Traduce un [DioException] a un [AppException] con mensaje para el usuario.
AppException mapDioException(DioException e) {
  final inner = e.error;
  if (inner is AppException) return inner;

  final status = e.response?.statusCode;
  final apiMessage = _apiMessage(e.response?.data);
  final detail = [
    '${e.requestOptions.method} ${e.requestOptions.uri}',
    'DioExceptionType.${e.type.name}',
    ?apiMessage,
    if (apiMessage == null && e.message != null) e.message!,
  ].join(' | ');

  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return AppException(
        type: AppErrorType.timeout,
        message: 'El servidor tardó demasiado en responder. Intenta de nuevo.',
        statusCode: status,
        technicalDetail: detail,
      );
    case DioExceptionType.connectionError:
      return AppException(
        type: AppErrorType.network,
        message: 'No hay conexión a internet o el servidor no está disponible.',
        statusCode: status,
        technicalDetail: detail,
      );
    case DioExceptionType.badCertificate:
      return AppException(
        type: AppErrorType.network,
        message: 'No se pudo establecer una conexión segura con el servidor.',
        statusCode: status,
        technicalDetail: detail,
      );
    case DioExceptionType.badResponse:
      return _fromStatus(status, detail);
    case DioExceptionType.cancel:
    case DioExceptionType.unknown:
      return AppException(
        type: AppErrorType.unknown,
        message: 'Ocurrió un error inesperado al consultar los partidos.',
        statusCode: status,
        technicalDetail: detail,
      );
  }
}

AppException _fromStatus(int? status, String detail) {
  final (type, message) = switch (status) {
    429 => (
      AppErrorType.rateLimit,
      'Se superó el límite de consultas a la API. Espera un minuto y vuelve a intentar.',
    ),
    401 || 403 => (
      AppErrorType.unauthorized,
      'La API rechazó la petición: la API key no es válida o no tiene acceso a este recurso.',
    ),
    404 => (AppErrorType.notFound, 'No se encontró la información solicitada.'),
    400 => (
      AppErrorType.badRequest,
      'La petición enviada a la API no es válida.',
    ),
    final s? when s >= 500 => (
      AppErrorType.server,
      'El servidor de partidos tiene problemas. Intenta más tarde.',
    ),
    _ => (
      AppErrorType.invalidResponse,
      'El servidor devolvió una respuesta inesperada.',
    ),
  };
  return AppException(
    type: type,
    message: message,
    statusCode: status,
    technicalDetail: detail,
  );
}

String? _apiMessage(Object? data) {
  if (data is Map && data['message'] is String) {
    return 'API: ${data['message']}';
  }
  return null;
}
