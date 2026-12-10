import 'package:material_ui/material_ui.dart';

import 'core/theme/neo_theme.dart';
import 'features/matches/domain/usecases/get_match_detail.dart';
import 'features/matches/domain/usecases/get_matches_by_date.dart';
import 'features/matches/presentation/pages/home_page.dart';

class FutbolHoyApp extends StatelessWidget {
  const FutbolHoyApp({
    super.key,
    required this.getMatchesByDate,
    required this.getMatchDetail,
    this.clock = DateTime.now,
  });

  final GetMatchesByDate getMatchesByDate;
  final GetMatchDetail getMatchDetail;
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fútbol Hoy',
      debugShowCheckedModeBanner: false,
      theme: buildNeoTheme(),
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: HomePage(
        getMatchesByDate: getMatchesByDate,
        getMatchDetail: getMatchDetail,
        clock: clock,
      ),
    );
  }
}
