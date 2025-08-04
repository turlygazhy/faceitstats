class MatchDetails {
  final String id;
  final String map;
  final List<String> teams;
  final List<int> score;
  final DateTime date;
  final Map<String, dynamic> playerStats;
  final String status;
  final Map<String, List<String>> teamPlayers;

  MatchDetails({
    required this.id,
    required this.map,
    required this.teams,
    required this.score,
    required this.date,
    required this.playerStats,
    required this.status,
    required this.teamPlayers,
  });

  factory MatchDetails.fromJson(Map<String, dynamic> json) {
    return MatchDetails(
      id: json['match_id'] ?? '',
      map: json['map'] ?? '',
      teams: List<String>.from(json['teams'] ?? []),
      score: List<int>.from(json['score'] ?? []),
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      playerStats: json['playerStats'] ?? {},
      status: json['status'] ?? '',
      teamPlayers: (json['teamPlayers'] as Map?)?.map((k, v) => MapEntry(k as String, List<String>.from(v))) ?? {},
    );
  }
}