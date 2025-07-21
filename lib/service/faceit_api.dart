import 'package:http/http.dart' as http;
import 'dart:convert';

class FaceitApi {
  static Future<List<String>> getFriendsInfo() async {
    final userResp = await http.get(
      Uri.parse('https://open.faceit.com/data/v4/players?nickname=t_yera'),
      headers: {'Authorization': 'Bearer 5327de47-8da4-48e5-bc86-988b09833474'},
    );
    final body = jsonDecode(userResp.body);
    final elo = body['games']['cs2']['faceit_elo'];
    print('My ELO: $elo');
    var friends = jsonDecode(userResp.body)['friends_ids'];
    for (var friend in friends) {
      final friendResp = await http.get(
        Uri.parse('https://open.faceit.com/data/v4/players/$friend'),
        headers: {
          'Authorization': 'Bearer 5327de47-8da4-48e5-bc86-988b09833474'
        },
      );
      final friendBody = jsonDecode(friendResp.body);
      print(
          '${friendBody['nickname']} ELO: ${friendBody['games']['cs2']['faceit_elo']}');
    }
    return [];
  }
}
