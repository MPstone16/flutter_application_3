import '../entities/football_match.dart';
import '../repositories/matches_repository.dart';

class GetMatchesByDate {
  const GetMatchesByDate(this._repository);

  final MatchesRepository _repository;

  Future<List<FootballMatch>> call(DateTime date) =>
      _repository.getMatchesByDate(DateTime(date.year, date.month, date.day));
}
