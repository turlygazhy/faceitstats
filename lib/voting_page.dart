import 'package:flutter/material.dart';
import 'package:faceitstats/service/faceit_api.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:faceitstats/backend/schema/structs/match_details.dart';

class VotingPage extends StatefulWidget {
  const VotingPage({super.key});

  static String routeName = 'VotingPage';
  static String routePath = '/votingPage';

  @override
  State<VotingPage> createState() => _VotingPageState();
}

class _VotingPageState extends State<VotingPage> {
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
  final List<double> myTeamWinrates = [
    0.62,
    0.55,
    0.48,
    0.51,
    0.44,
    0.53,
    0.49
  ];
  final List<double> enemyTeamWinrates = [
    0.58,
    0.60,
    0.50,
    0.47,
    0.52,
    0.48,
    0.54
  ];
  final List<Map<String, dynamic>> myTeamPlayers = [
    {'nick': 'Player1', 'winrate': 0.65},
    {'nick': 'Player2', 'winrate': 0.60},
    {'nick': 'Player3', 'winrate': 0.55},
    {'nick': 'Player4', 'winrate': 0.50},
    {'nick': 'Player5', 'winrate': 0.70},
    {'nick': 'Player6', 'winrate': 0.58},
    {'nick': 'Player7', 'winrate': 0.61},
  ];
  final List<Map<String, dynamic>> enemyTeamPlayers = [
    {'nick': 'Enemy1', 'winrate': 0.60},
    {'nick': 'Enemy2', 'winrate': 0.62},
    {'nick': 'Enemy3', 'winrate': 0.58},
    {'nick': 'Enemy4', 'winrate': 0.55},
    {'nick': 'Enemy5', 'winrate': 0.65},
    {'nick': 'Enemy6', 'winrate': 0.57},
    {'nick': 'Enemy7', 'winrate': 0.63},
  ];
  final String matchName = 'my_team vs enemy_team';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Предпросмотр матча')),
      body: FutureBuilder<MatchDetails>(
        future: FaceitApi.getLastMatchDetails(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Ошибка: \n ${snapshot.error}'));
          }
          final match = snapshot.data!;
          final matchName = match.teams.length == 2
              ? '${match.teams[0]} vs ${match.teams[1]}'
              : 'Матч';
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Название матча
                Text(
                  matchName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  match.status,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, color: Colors.grey),
                ),
                const SizedBox(height: 24),
                // Radar Chart
                SizedBox(
                  height: 300,
                  child: RadarChart(
                    RadarChartData(
                      dataSets: [
                        RadarDataSet(
                          fillColor: Colors.blue.withOpacity(0.3),
                          borderColor: Colors.blue,
                          entryRadius: 2,
                          dataEntries: myTeamWinrates
                              .map((e) => RadarEntry(value: e))
                              .toList(),
                          borderWidth: 3,
                        ),
                        RadarDataSet(
                          fillColor: Colors.red.withOpacity(0.3),
                          borderColor: Colors.red,
                          entryRadius: 2,
                          dataEntries: enemyTeamWinrates
                              .map((e) => RadarEntry(value: e))
                              .toList(),
                          borderWidth: 3,
                        ),
                      ],
                      radarBackgroundColor: Colors.transparent,
                      radarBorderData: const BorderSide(color: Colors.grey),
                      titleTextStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                      getTitle: (index, angle) =>
                          RadarChartTitle(text: maps[index]),
                      tickCount: 5,
                      ticksTextStyle:
                          const TextStyle(fontSize: 12, color: Colors.grey),
                      tickBorderData: const BorderSide(color: Colors.grey),
                      gridBorderData: const BorderSide(color: Colors.grey),
                    ),
                    swapAnimationDuration: const Duration(milliseconds: 400),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _legendDot(Colors.blue),
                    const SizedBox(width: 4),
                    const Text('Твоя команда'),
                    const SizedBox(width: 16),
                    _legendDot(Colors.red),
                    const SizedBox(width: 4),
                    const Text('Соперник'),
                  ],
                ),
                const SizedBox(height: 24),
                // Блоки с информацией о командах
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Твоя команда
                    Expanded(
                      child: _teamBlock(
                        title: 'Твоя команда',
                        color: Colors.blue,
                        teamWinrate: myTeamWinrates[0],
                        players: myTeamPlayers,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Команда соперника
                    Expanded(
                      child: _teamBlock(
                        title: 'Соперник',
                        color: Colors.red,
                        teamWinrate: enemyTeamWinrates[0],
                        players: enemyTeamPlayers,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _legendDot(Color color) => Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      );

  Widget _teamBlock({
    required String title,
    required Color color,
    required double teamWinrate,
    required List<Map<String, dynamic>> players,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Winrate по карте: ${(teamWinrate * 100).toStringAsFixed(1)}%',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            ...players.map((p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          p['nick'],
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                      Text(
                        '${(p['winrate'] * 100).toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 15, color: color),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
