import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/config/env.dart';
import 'core/network/dio_client.dart';
import 'core/utils/app_logger.dart';
import 'features/matches/data/datasources/matches_remote_data_source.dart';
import 'features/matches/data/repositories/matches_repository_impl.dart';
import 'features/matches/domain/usecases/get_match_detail.dart';
import 'features/matches/domain/usecases/get_matches_by_date.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Intl.defaultLocale = 'es';
  await initializeDateFormatting('es');

  if (!Env.hasFootballApiKey) {
    AppLogger.error(
      'FOOTBALL_API_KEY no definida. Ejecuta: '
      'flutter run --dart-define-from-file=env.json',
    );
  }

  // Composición de dependencias (Data -> Domain -> Presentation).
  final repository = MatchesRepositoryImpl(
    MatchesRemoteDataSourceImpl(createFootballDio()),
  );

  runApp(
    FutbolHoyApp(
      getMatchesByDate: GetMatchesByDate(repository),
      getMatchDetail: GetMatchDetail(repository),
    ),
  );
}
