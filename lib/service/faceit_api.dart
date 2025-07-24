import 'package:faceitstats/backend/schema/structs/player_info_struct.dart';
import 'package:faceitstats/service/saved_data.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FaceitApi {
  static Future<List<PlayerInfoStruct>> getFriendsInfo() async {
    List<PlayerInfoStruct> result = [];
    var nick = "t_yera";
    final userResp = await http.get(
      Uri.parse('https://open.faceit.com/data/v4/players?nickname=$nick'),
      headers: {'Authorization': 'Bearer 5327de47-8da4-48e5-bc86-988b09833474'},
    );
    final body = jsonDecode(userResp.body);
    var playerInfo = parsePlayerInfoStruct(body);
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
      result.add(parsePlayerInfoStruct(friendBody));
    }
    return result;
  }

  static PlayerInfoStruct parsePlayerInfoStruct(Map<String, dynamic> body) {
    var cs2 = body['games']['cs2'];
    return PlayerInfoStruct(
        id: body['player_id'],
        nick: body['nickname'],
        lvl: cs2['skill_level'],
        elo: cs2['faceit_elo'],
        matches: 0,
        winRate: 0,
        kd: 0,
        averageKills: 0);
  }

  static Future<String> getLastMatchDetails() async {
    //todo should be MatchDetails
    var matchResp = await http.get(
      Uri.parse(
          'https://open.faceit.com/data/v4/players/${SavedData.playerInfo?.id}/history'),
      headers: {'Authorization': 'Bearer 5327de47-8da4-48e5-bc86-988b09833474'},
    );
    var matchBody = jsonDecode(matchResp.body);
    return matchBody.toString();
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
}
