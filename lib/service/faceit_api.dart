import 'package:faceitstats/backend/schema/structs/player_info_struct.dart';
import 'package:faceitstats/service/saved_data.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:faceitstats/backend/schema/structs/match_details.dart';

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

  static Future<PlayerInfoStruct> parsePlayerInfoStruct(Map<String, dynamic> body) async {
    var cs2 = body['games']['cs2'];
    final playerId = body['player_id'];
    int matches = 0;
    double winRate = 0;
    double kd = 0;
    double adr = 0;
    if (playerId != null) {
      final statsResp = await http.get(
        Uri.parse('https://open.faceit.com/data/v4/players/$playerId/stats/cs2'),
        headers: {'Authorization': 'Bearer 5327de47-8da4-48e5-bc86-988b09833474'},
      );
      final statsBody = jsonDecode(statsResp.body);
      final lifetime = statsBody['lifetime'] ?? {};
      matches = int.tryParse(lifetime['Matches']?.toString() ?? '') ?? 0;
      winRate = double.tryParse(lifetime['Win Rate %']?.toString() ?? '') ?? 0;
      // Если winRate > 100, делим на 100 (API иногда возвращает 4700 вместо 47)
      if (winRate > 100) winRate = winRate / 100;
      kd = double.tryParse(lifetime['Average K/D Ratio']?.toString() ?? '') ?? 0;
      adr = double.tryParse(lifetime['ADR']?.toString() ?? '') ?? 0.0;
    }
    return PlayerInfoStruct(
      nick: body['nickname'],
      lvl: cs2['skill_level'],
      elo: cs2['faceit_elo'],
      matches: matches,
      winRate: winRate,
      kd: kd,
      adr: adr,
    );
  }
}
