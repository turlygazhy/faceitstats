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
                // --- Новый блок: статистика по картам для обеих команд ---
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(maps.length, (i) {
                    final mapName = maps[i];
                    // Примерные данные для команд
                    final myTeamGames = 10 + i * 2;
                    final myTeamWinrate = (0.55 + i * 0.03).clamp(0.0, 1.0);
                    final enemyTeamGames = 12 + i * 2;
                    final enemyTeamWinrate = (0.50 + i * 0.04).clamp(0.0, 1.0);
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mapName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              // Твоя команда
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.blue, width: 1),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Твоя команда', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                                      const SizedBox(height: 4),
                                      Text('Матчей: $myTeamGames'),
                                      Text('Winrate: ${(myTeamWinrate * 100).toStringAsFixed(1)}%'),
                                      const SizedBox(height: 8),
                                      // Таблица по игрокам
                                      Table(
                                        columnWidths: const {
                                          0: FlexColumnWidth(2),
                                          1: FlexColumnWidth(2),
                                          2: FlexColumnWidth(2),
                                        },
                                        border: TableBorder.all(color: Colors.blue, width: 0.5),
                                        children: [
                                          TableRow(
                                            decoration: const BoxDecoration(color: Color(0xFFE3F2FD)),
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.all(4),
                                                child: Text('Игрок', style: TextStyle(fontWeight: FontWeight.bold)),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.all(4),
                                                child: Text('Матчей', style: TextStyle(fontWeight: FontWeight.bold)),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.all(4),
                                                child: Text('Побед %', style: TextStyle(fontWeight: FontWeight.bold)),
                                              ),
                                            ],
                                          ),
                                          ...List.generate(5, (idx) {
                                            // Примерные данные игроков
                                            final player = 'Player${idx + 1}';
                                            final games = 5 + idx + i;
                                            final winrate = (0.5 + 0.05 * idx + 0.01 * i).clamp(0.0, 1.0);
                                            return TableRow(
                                              children: [
                                                Padding(
                                                  padding: EdgeInsets.all(4),
                                                  child: Text(player),
                                                ),
                                                Padding(
                                                  padding: EdgeInsets.all(4),
                                                  child: Text(games.toString()),
                                                ),
                                                Padding(
                                                  padding: EdgeInsets.all(4),
                                                  child: Text('${(winrate * 100).toStringAsFixed(1)}%'),
                                                ),
                                              ],
                                            );
                                          }),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Соперник
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.red, width: 1),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Соперник', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                                      const SizedBox(height: 4),
                                      Text('Матчей: $enemyTeamGames'),
                                      Text('Winrate: ${(enemyTeamWinrate * 100).toStringAsFixed(1)}%'),
                                      const SizedBox(height: 8),
                                      // Таблица по игрокам соперника
                                      Table(
                                        columnWidths: const {
                                          0: FlexColumnWidth(2),
                                          1: FlexColumnWidth(2),
                                          2: FlexColumnWidth(2),
                                        },
                                        border: TableBorder.all(color: Colors.red, width: 0.5),
                                        children: [
                                          TableRow(
                                            decoration: const BoxDecoration(color: Color(0xFFFFEBEE)),
                                            children: [
                                              Padding(
                                                padding: EdgeInsets.all(4),
                                                child: Text('Игрок', style: TextStyle(fontWeight: FontWeight.bold)),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.all(4),
                                                child: Text('Матчей', style: TextStyle(fontWeight: FontWeight.bold)),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.all(4),
                                                child: Text('Побед %', style: TextStyle(fontWeight: FontWeight.bold)),
                                              ),
                                            ],
                                          ),
                                          ...List.generate(5, (idx) {
                                            // Примерные данные игроков соперника
                                            final player = 'Enemy${idx + 1}';
                                            final games = 6 + idx + i;
                                            final winrate = (0.48 + 0.04 * idx + 0.01 * i).clamp(0.0, 1.0);
                                            return TableRow(
                                              children: [
                                                Padding(
                                                  padding: EdgeInsets.all(4),
                                                  child: Text(player),
                                                ),
                                                Padding(
                                                  padding: EdgeInsets.all(4),
                                                  child: Text(games.toString()),
                                                ),
                                                Padding(
                                                  padding: EdgeInsets.all(4),
                                                  child: Text('${(winrate * 100).toStringAsFixed(1)}%'),
                                                ),
                                              ],
                                            );
                                          }),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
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
