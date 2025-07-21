import 'package:faceitstats/backend/schema/structs/player_info_struct.dart';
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
    result.add(parsePlayerInfoStruct(body));
    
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
return PlayerInfoStruct(nick: body['nickname'], lvl: cs2['skill_level'], elo: cs2['faceit_elo'], matches: 0, winRate: 0, kd: 0, averageKills: 0);
  }
}
