import 'package:faceitstats/model/schema/structs/player_info_struct.dart';
import 'package:faceitstats/controller/service/saved_data.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:faceitstats/model/schema/structs/match_details.dart';

class FaceitApi {
  static Future<List<PlayerInfoStruct>> getFriendsInfo() async {
    List<PlayerInfoStruct> result = [];
    var nick = "t_yera";
    final userResp = await http.get(
      Uri.parse('https://open.faceit.com/data/v4/players?nickname=$nick'),
      headers: {'Authorization': 'Bearer 5327de47-8da4-48e5-bc86-988b09833474'},
    );
    final body = jsonDecode(userResp.body);
    final playerInfo = await parsePlayerInfoStruct(body);
    SavedData.playerInfo = playerInfo;
    result.add(playerInfo);

    var friends = jsonDecode(userResp.body)['friends_ids'];
    for (var friend in friends) {
      final friendResp = await http.get(
        Uri.parse('https://open.faceit.com/data/v4/players/$friend'),
        headers: {
          'Authorization': 'Bearer 5327de47-8da4-48e5-bc86-988b09833474'
        },
      );
      final friendBody = jsonDecode(friendResp.body);
      final friendInfo = await parsePlayerInfoStruct(friendBody);
      result.add(friendInfo);
    }
    return result;
  }

  static Future<PlayerInfoStruct> parsePlayerInfoStruct(
      Map<String, dynamic> body) async {
    var cs2 = body['games']['cs2'];
    final playerId = body['player_id'];
    int matches = 0;
    double winRate = 0;
    double kd = 0;
    double adr = 0;
    if (playerId != null) {
      final statsResp = await http.get(
        Uri.parse(
            'https://open.faceit.com/data/v4/players/$playerId/stats/cs2'),
        headers: {
          'Authorization': 'Bearer 5327de47-8da4-48e5-bc86-988b09833474'
        },
      );
      final statsBody = jsonDecode(statsResp.body);
      final lifetime = statsBody['lifetime'] ?? {};
      matches = int.tryParse(lifetime['Matches']?.toString() ?? '') ?? 0;
      winRate = double.tryParse(lifetime['Win Rate %']?.toString() ?? '') ?? 0;
      // Если winRate > 100, делим на 100 (API иногда возвращает 4700 вместо 47)
      if (winRate > 100) winRate = winRate / 100;
      kd =
          double.tryParse(lifetime['Average K/D Ratio']?.toString() ?? '') ?? 0;
      adr = double.tryParse(lifetime['ADR']?.toString() ?? '') ?? 0.0;
    }
    return PlayerInfoStruct(
      id: playerId,
      nick: body['nickname'],
      lvl: cs2['skill_level'],
      elo: cs2['faceit_elo'],
      matches: matches,
      winRate: winRate,
      kd: kd,
      adr: adr,
    );
  }

  // Получить статистику по картам для игрока: сколько матчей и winrate по каждой карте
  static Future<Map<String, Map<String, dynamic>>> getPlayerMapStats(
      String playerId) async {
    final resp = await http.get(
      Uri.parse('https://open.faceit.com/data/v4/players/$playerId/stats/cs2'),
      headers: {'Authorization': 'Bearer 5327de47-8da4-48e5-bc86-988b09833474'},
    );
    final body = jsonDecode(resp.body);
    final List<dynamic> segments = body['segments'] ?? [];
    final Map<String, Map<String, dynamic>> result = {};
    for (final seg in segments) {
      if (seg['mode'] == '5v5' && seg['label'] != null) {
        final mapName = seg['label'];
        final stats = seg['stats'] ?? {};
        final matches = int.tryParse(stats['Matches'] ?? '0') ?? 0;
        final wins = int.tryParse(stats['Wins'] ?? '0') ?? 0;
        final winrate = matches > 0 ? wins / matches : 0.0;
        result[mapName] = {
          'matches': matches,
          'winrate': winrate,
        };
      }
    }
    return result;
  }

  static Future<MatchDetails> getLastMatchDetails() async {
    final playerId = SavedData.playerInfo?.id;
    if (playerId == null) {
      throw Exception('Player ID is null');
    }
    // Получаем историю матчей
    final historyResp = await http.get(
      Uri.parse('https://open.faceit.com/data/v4/players/$playerId/history'),
      headers: {'Authorization': 'Bearer 5327de47-8da4-48e5-bc86-988b09833474'},
    );
    final historyBody = jsonDecode(historyResp.body);
    final items = historyBody['items'];
    List matches;
    if (items is List) {
      matches = items;
    } else if (items is Map) {
      matches = [items];
    } else {
      throw Exception('No matches found');
    }
    if (matches.isEmpty) {
      throw Exception('No matches found');
    }
    final lastMatchId = matches[0]['match_id'];
    // Получаем детали последнего матча
    final matchResp = await http.get(
      Uri.parse('https://open.faceit.com/data/v4/matches/$lastMatchId'),
      headers: {'Authorization': 'Bearer 5327de47-8da4-48e5-bc86-988b09833474'},
    );
    final matchBody = jsonDecode(matchResp.body);
    // Собираем MatchDetails
    final map = matchBody['voting']?['map']['pick'] ?? '';
    List<String> teams = [];
    final teamsRaw = matchBody['teams'];
    if (teamsRaw is Map) {
      teams = teamsRaw.values.map((t) => t['name'] as String? ?? '').toList();
    } else if (teamsRaw is List) {
      teams = teamsRaw.map((t) => t['name'] as String? ?? '').toList();
    } else {
      teams = [];
    }
    List<int> score = [];
    final scoreRaw = matchBody['results']?['score'];
    if (scoreRaw is List) {
      score = scoreRaw.map((s) => int.tryParse(s.toString()) ?? 0).toList();
    } else if (scoreRaw is Map) {
      score =
          scoreRaw.values.map((s) => int.tryParse(s.toString()) ?? 0).toList();
    } else {
      score = [];
    }
    final date = DateTime.tryParse(matchBody['started_at']?.toString() ?? '') ??
        DateTime.now();
    final playerStats = matchBody['stats'] ?? {}; //todo
    final statusRaw = matchBody['status'];
    String status;
    if (statusRaw is List) {
      status = statusRaw.isNotEmpty ? statusRaw.first.toString() : '';
    } else if (statusRaw is String) {
      status = statusRaw;
    } else if (statusRaw != null) {
      status = statusRaw.toString();
    } else {
      status = '';
    }
    // Получаем список игроков по командам
    Map<String, List<String>> teamPlayers = {};
    if (teamsRaw is Map) {
      teamsRaw.forEach((key, value) {
        final teamName = value['name'] as String? ?? key;
        final players = (value['roster'] as List?)
                ?.map((p) => p['nickname'] as String? ?? '')
                .toList() ??
            [];
        teamPlayers[teamName] = players;
      });
    }
    return MatchDetails(
      id: lastMatchId,
      map: map[0],
      teams: List<String>.from(teams),
      score: List<int>.from(score),
      date: date,
      playerStats: {},
      status: status,
      teamPlayers: teamPlayers,
    );
  }
}
