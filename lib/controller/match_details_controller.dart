import 'package:flutter/material.dart';
import 'package:faceitstats/controller/service/faceit_api.dart';
import 'package:faceitstats/model/schema/structs/match_details.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:faceitstats/controller/service/saved_data.dart';
import 'package:faceitstats/controller/service/stats_helper.dart';

class MatchDetailsController extends ChangeNotifier {
  // Временные данные для примера
  final List<String> maps = [
    'Mirage',
    'Dust2',
    'Inferno',
    'Overpass',
    'Nuke',
    'Ancient',
    'Train'
  ];

  // Кэш для статистики по игрокам: {nickname: {map: {matches, winrate}}}
  final Map<String, Map<String, Map<String, dynamic>>> _playerMapStatsCache = {};

  // Состояние загрузки
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Данные матча
  MatchDetails? _matchDetails;
  MatchDetails? get matchDetails => _matchDetails;

  // Ошибка
  String? _error;
  String? get error => _error;

  // Получить статистику игрока по картам
  Future<void> loadPlayerStats(List<String> allPlayers) async {
    for (final nick in allPlayers) {
      if (!_playerMapStatsCache.containsKey(nick)) {
        try {
          // Получить player_id по нику (упрощённо, можно оптимизировать)
          final resp = await http.get(
            Uri.parse('https://open.faceit.com/data/v4/players?nickname=$nick'),
            headers: {
              'Authorization': 'Bearer 5327de47-8da4-48e5-bc86-988b09833474'
            },
          );
          final body = jsonDecode(resp.body);
          final playerId = body['player_id'];
          if (playerId != null) {
            final stats = await FaceitApi.getPlayerMapStats(playerId);
            _playerMapStatsCache[nick] = stats;
          }
        } catch (e) {
          _playerMapStatsCache[nick] = {};
        }
      }
    }
  }

  // Загрузить данные матча
  Future<void> loadMatchDetails() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _matchDetails = await FaceitApi.getLastMatchDetails();
      
      if (_matchDetails != null) {
        final teamPlayersMap = _matchDetails!.teamPlayers ?? <String, List<String>>{};
        final allPlayers = <String>[];
        
        for (final team in _matchDetails!.teams) {
          final players = teamPlayersMap[team] ?? [];
          allPlayers.addAll(players);
        }
        
        await loadPlayerStats(allPlayers);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Получить команды и игроков
  Map<String, dynamic> getTeamsInfo() {
    if (_matchDetails == null) return {};

    final teamPlayersMap = _matchDetails!.teamPlayers ?? <String, List<String>>{};
    String myTeamName = '';
    String enemyTeamName = '';
    List<String> myTeamPlayers = [];
    List<String> enemyTeamPlayers = [];
    final myNick = SavedData.playerInfo?.nick;

    for (final team in _matchDetails!.teams) {
      final players = teamPlayersMap[team] ?? [];
      if (players.contains(myNick)) {
        myTeamName = team;
        myTeamPlayers = players;
      } else {
        enemyTeamName = team;
        enemyTeamPlayers = players;
      }
    }

    return {
      'myTeamName': myTeamName,
      'enemyTeamName': enemyTeamName,
      'myTeamPlayers': myTeamPlayers,
      'enemyTeamPlayers': enemyTeamPlayers,
      'allPlayers': [...myTeamPlayers, ...enemyTeamPlayers],
    };
  }

  // Вычислить radar значения для команды
  double calcRadarValue(List<String> players, String map) {
    final statsHelper = StatsHelper();
    double sum = 0;
    int count = 0;
    
    for (final player in players) {
      final mapStats = _playerMapStatsCache[player]?[map];
      if (mapStats != null) {
        final winRate = (mapStats['winrate'] ?? 0.0) * 100.0;
        final matches = mapStats['matches'] ?? 0;
        sum += statsHelper.evaluatePlayerStrength(winRate: winRate, matches: matches);
        count++;
      }
    }
    
    return count > 0 ? sum / count : 0.0;
  }

  // Получить radar значения для обеих команд
  Map<String, List<double>> getRadarValues() {
    final teamsInfo = getTeamsInfo();
    final myTeamPlayers = teamsInfo['myTeamPlayers'] as List<String>;
    final enemyTeamPlayers = teamsInfo['enemyTeamPlayers'] as List<String>;

    final myTeamRadarValues = maps.map((m) => calcRadarValue(myTeamPlayers, m)).toList();
    final enemyTeamRadarValues = maps.map((m) => calcRadarValue(enemyTeamPlayers, m)).toList();

    return {
      'myTeam': myTeamRadarValues,
      'enemyTeam': enemyTeamRadarValues,
    };
  }

  // Получить статистику команды по карте
  Map<String, dynamic> getTeamStatsForMap(String mapName, List<String> players) {
    num totalGames = 0;
    num totalWins = 0;
    int playersWithStats = 0;
    
    for (final player in players) {
      final mapStats = _playerMapStatsCache[player]?[mapName];
      if (mapStats != null) {
        final matches = mapStats['matches'] ?? 0;
        final winrate = mapStats['winrate'] ?? 0.0;
        totalGames += matches;
        totalWins += (matches * winrate).toInt();
        playersWithStats++;
      }
    }
    
    final games = playersWithStats > 0 ? (totalGames / playersWithStats).toInt() : 0;
    final wins = totalWins.toInt();
    final winrate = totalGames > 0 ? totalWins / totalGames : 0.0;

    return {
      'games': games,
      'wins': wins,
      'winrate': winrate,
    };
  }

  // Получить статистику игрока по карте
  Map<String, dynamic>? getPlayerStatsForMap(String player, String mapName) {
    final mapStats = _playerMapStatsCache[player]?[mapName];
    if (mapStats == null) return null;

    final games = mapStats['matches']?.toString() ?? '-';
    final winrate = mapStats['winrate'] != null
        ? '${(mapStats['winrate'] * 100).toStringAsFixed(1)}%'
        : '-';

    return {
      'games': games,
      'winrate': winrate,
    };
  }

  // Получить название матча
  String getMatchName() {
    if (_matchDetails == null) return 'Матч';
    
    return _matchDetails!.teams.length == 2
        ? '${_matchDetails!.teams[0]} vs ${_matchDetails!.teams[1]}'
        : 'Матч';
  }

  // Получить статус матча
  String getMatchStatus() {
    return _matchDetails?.status ?? '';
  }

  // Очистить кэш
  void clearCache() {
    _playerMapStatsCache.clear();
    notifyListeners();
  }
} 