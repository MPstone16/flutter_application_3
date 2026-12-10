import 'package:material_ui/material_ui.dart';

import '../errors/app_exception.dart';
import '../theme/neo_theme.dart';
import 'neo_card.dart';

/// Indicador de carga: un balón que gira dentro de una caja.
class NeoLoading extends StatefulWidget {
  const NeoLoading({super.key, this.message = 'Cargando partidos'});

  final String message;

  @override
  State<NeoLoading> createState() => _NeoLoadingState();
}

class _NeoLoadingState extends State<NeoLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          NeoCard(
            color: NeoColors.pitch,
            padding: const EdgeInsets.all(16),
            child: RotationTransition(
              turns: _controller,
              child: const Icon(
                Icons.sports_soccer,
                size: 44,
                color: NeoColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '${widget.message.toUpperCase()}...',
            style: NeoText.label(14, weight: 700, letterSpacing: 1.5),
          ),
        ],
      ),
    );
  }
}

/// Mensaje centrado cuando no hay partidos.
class NeoEmptyState extends StatelessWidget {
  const NeoEmptyState({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: NeoCard(
          color: NeoColors.white,
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: NeoColors.yellowCard,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: NeoColors.ink,
                    width: NeoSizes.border,
                  ),
                ),
                child: const Icon(
                  Icons.sports_soccer,
                  size: 34,
                  color: NeoColors.ink,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: NeoText.heading(19),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Error comprensible + detalle técnico (tipo y código HTTP) + reintento.
class NeoErrorState extends StatelessWidget {
  const NeoErrorState({super.key, required this.error, required this.onRetry});

  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final e = error is AppException
        ? error as AppException
        : AppException(
            type: AppErrorType.unknown,
            message: 'Ocurrió un error inesperado.',
            technicalDetail: '$error',
          );

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: NeoCard(
          color: NeoColors.redCard,
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.flag, color: NeoColors.ink, size: 28),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('¡FUERA DE JUEGO!', style: NeoText.heading(22)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(e.message, style: NeoText.label(16, weight: 600)),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: NeoColors.white,
                  border: Border.all(color: NeoColors.ink, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'DETALLE TÉCNICO',
                      style: NeoText.label(
                        11,
                        weight: 700,
                        letterSpacing: 1.5,
                        color: NeoColors.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tipo: ${e.type.code}',
                      style: NeoText.label(13, weight: 700),
                    ),
                    Text(
                      'Código HTTP: ${e.statusCode ?? 'N/A'}',
                      style: NeoText.label(13, weight: 700),
                    ),
                    if (e.technicalDetail != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        e.technicalDetail!,
                        style: NeoText.label(11, weight: 500),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              NeoButton(
                label: 'Reintentar',
                icon: Icons.refresh,
                color: NeoColors.white,
                expand: true,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
