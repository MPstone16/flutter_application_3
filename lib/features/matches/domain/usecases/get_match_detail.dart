import '../entities/football_match.dart';
import '../repositories/matches_repository.dart';

class GetMatchDetail {
  const GetMatchDetail(this._repository);

  final MatchesRepository _repository;

  Future<FootballMatch> call(int matchId) =>
      _repository.getMatchDetail(matchId);
}
