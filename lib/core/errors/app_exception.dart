/// Tipos de error que la app distingue para informar al usuario.
enum AppErrorType {
  network('ERROR_DE_RED'),
  timeout('TIMEOUT'),
  rateLimit('RATE_LIMIT'),
  unauthorized('NO_AUTORIZADO'),
  notFound('NO_ENCONTRADO'),
  server('ERROR_DEL_SERVIDOR'),
  badRequest('PETICION_INVALIDA'),
  invalidResponse('RESPUESTA_INVALIDA'),
  missingApiKey('API_KEY_FALTANTE'),
  unknown('DESCONOCIDO');

  const AppErrorType(this.code);

  /// Identificador técnico que se muestra en el detalle del error.
  final String code;
}

/// Excepción de la aplicación: lleva un mensaje comprensible para el usuario
/// y el detalle técnico (tipo, código HTTP y causa) para el desarrollador.
class AppException implements Exception {
  const AppException({
    required this.type,
    required this.message,
    this.statusCode,
    this.technicalDetail,
  });

  final AppErrorType type;
  final String message;
  final int? statusCode;
  final String? technicalDetail;

  /// Resumen técnico de una línea: `TIMEOUT · HTTP 429`.
  String get technicalSummary =>
      statusCode == null ? type.code : '${type.code} · HTTP $statusCode';

  @override
  String toString() =>
      'AppException($technicalSummary): $message'
      '${technicalDetail == null ? '' : ' | $technicalDetail'}';
}
