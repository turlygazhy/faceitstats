import 'package:flutter/material.dart';
import 'package:faceitstats/controller/service/faceit_api.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:faceitstats/model/schema/structs/match_details.dart';
import 'dart:convert'; // Added for jsonDecode
import 'package:http/http.dart' as http; // Added for http
import 'package:faceitstats/controller/service/saved_data.dart';
import 'package:faceitstats/controller/service/stats_helper.dart';
import 'package:go_router/go_router.dart';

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

  // Кэш для статистики по игрокам: {nickname: {map: {matches, winrate}}}
  final Map<String, Map<String, Map<String, dynamic>>> _playerMapStatsCache =
      {};

  Future<void> _loadPlayerStats(List<String> allPlayers) async {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Предпросмотр матча'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.pushNamed('DashboardPage');
          },
        ),
      ),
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

          // Определяем команды и игроков
          final teamPlayersMap = match.teamPlayers ?? <String, List<String>>{};
          String myTeamName = '';
          String enemyTeamName = '';
          List<String> myTeamPlayers = [];
          List<String> enemyTeamPlayers = [];
          final myNick = SavedData.playerInfo?.nick;
          for (final team in match.teams) {
            final players = teamPlayersMap[team] ?? [];
            if (players.contains(myNick)) {
              myTeamName = team;
              myTeamPlayers = players;
            } else {
              enemyTeamName = team;
              enemyTeamPlayers = players;
            }
          }
          final allPlayers = [...myTeamPlayers, ...enemyTeamPlayers];

          return FutureBuilder<void>(
            future: _loadPlayerStats(allPlayers),
            builder: (context, statsSnapshot) {
              if (statsSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              // Radar values calculation
              final statsHelper = StatsHelper();
              double calcRadarValue(List<String> players, String map) {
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
              final myTeamRadarValues = maps.map((m) => calcRadarValue(myTeamPlayers, m)).toList();
              final enemyTeamRadarValues = maps.map((m) => calcRadarValue(enemyTeamPlayers, m)).toList();

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Название матча
                    Text(
                      matchName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 32, fontWeight: FontWeight.bold),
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
                              dataEntries: myTeamRadarValues
                                  .map((e) => RadarEntry(value: e))
                                  .toList(),
                              borderWidth: 3,
                            ),
                            RadarDataSet(
                              fillColor: Colors.red.withOpacity(0.3),
                              borderColor: Colors.red,
                              entryRadius: 2,
                              dataEntries: enemyTeamRadarValues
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
                        swapAnimationDuration:
                            const Duration(milliseconds: 400),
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
                    // --- Новый блок: командная инфо всегда видна, игроки — экспандабл ---
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(maps.length, (i) {
                        final mapName = maps[i];
                        // Получаем реальные списки игроков
                        String myTeamName = '';
                        String enemyTeamName = '';
                        List<String> myTeamPlayers = [];
                        List<String> enemyTeamPlayers = [];
                        final myNick = SavedData.playerInfo?.nick;
                        for (final team in match.teams) {
                          final players = teamPlayersMap[team] ?? [];
                          if (players.contains(myNick)) {
                            myTeamName = team;
                            myTeamPlayers = players;
                          } else {
                            enemyTeamName = team;
                            enemyTeamPlayers = players;
                          }
                        }

                        // Radar values calculation
                        final statsHelper = StatsHelper();
                        double calcRadarValue(
                            List<String> players, String map) {
                          double sum = 0;
                          int count = 0;
                          for (final player in players) {
                            final mapStats = _playerMapStatsCache[player]?[map];
                            if (mapStats != null) {
                              final winRate =
                                  (mapStats['winrate'] ?? 0.0) * 100.0;
                              final matches = mapStats['matches'] ?? 0;
                              sum += statsHelper.evaluatePlayerStrength(
                                  winRate: winRate, matches: matches);
                              count++;
                            }
                          }
                          return count > 0 ? sum / count : 0.0;
                        }

                        // Radar values for all maps (for this team)
                        final myTeamRadarValues = maps.map((m) {
                          final value = calcRadarValue(myTeamPlayers, m);
                          print(
                              'LOG: Команда $myTeamName, карта $m, сила $value');
                          return value;
                        }).toList();
                        final enemyTeamRadarValues = maps.map((m) {
                          final value = calcRadarValue(enemyTeamPlayers, m);
                          print(
                              'LOG: Команда $enemyTeamName, карта $m, сила $value');
                          return value;
                        }).toList();
                        final allRadarValues = [
                          ...myTeamRadarValues,
                          ...enemyTeamRadarValues
                        ];
                        final radarMax = allRadarValues.isNotEmpty
                            ? allRadarValues.reduce((a, b) => a > b ? a : b)
                            : 1.0;

                        // Подсчёт средних значений для своей команды
                        num myTeamTotalGames = 0;
                        num myTeamTotalWins = 0;
                        int myTeamPlayersWithStats = 0;
                        for (final player in myTeamPlayers) {
                          final mapStats =
                              _playerMapStatsCache[player]?[maps[i]];
                          if (mapStats != null) {
                            final matches = mapStats['matches'] ?? 0;
                            final winrate = mapStats['winrate'] ?? 0.0;
                            myTeamTotalGames += matches;
                            myTeamTotalWins += (matches * winrate).toInt();
                            myTeamPlayersWithStats++;
                          }
                        }
                        final myTeamGames = myTeamPlayersWithStats > 0
                            ? (myTeamTotalGames / myTeamPlayersWithStats)
                                .toInt()
                            : 0;
                        final myTeamWins = myTeamTotalWins.toInt();
                        final myTeamWinrate = myTeamTotalGames > 0
                            ? myTeamTotalWins / myTeamTotalGames
                            : 0.0;

                        // Подсчёт средних значений для соперника
                        num enemyTeamTotalGames = 0;
                        num enemyTeamTotalWins = 0;
                        int enemyTeamPlayersWithStats = 0;
                        for (final player in enemyTeamPlayers) {
                          final mapStats =
                              _playerMapStatsCache[player]?[maps[i]];
                          if (mapStats != null) {
                            final matches = mapStats['matches'] ?? 0;
                            final winrate = mapStats['winrate'] ?? 0.0;
                            enemyTeamTotalGames += matches;
                            enemyTeamTotalWins += (matches * winrate).toInt();
                            enemyTeamPlayersWithStats++;
                          }
                        }
                        final enemyTeamGames = enemyTeamPlayersWithStats > 0
                            ? (enemyTeamTotalGames / enemyTeamPlayersWithStats)
                                .toInt()
                            : 0;
                        final enemyTeamWins = enemyTeamTotalWins.toInt();
                        final enemyTeamWinrate = enemyTeamTotalGames > 0
                            ? enemyTeamTotalWins / enemyTeamTotalGames
                            : 0.0;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.map,
                                      color: Colors.grey[700], size: 20),
                                  const SizedBox(width: 6),
                                  Text(
                                    mapName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Table(
                                border: TableBorder.all(
                                    color: Colors.grey.shade300, width: 1),
                                columnWidths: const {
                                  0: FlexColumnWidth(2),
                                  1: FlexColumnWidth(3),
                                  2: FlexColumnWidth(3),
                                },
                                children: [
                                  TableRow(
                                    decoration:
                                        BoxDecoration(color: Colors.grey[100]),
                                    children: [
                                      const SizedBox(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8),
                                        color: Colors.blue.withOpacity(0.15),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.groups,
                                                color: Colors.blue, size: 18),
                                            const SizedBox(width: 4),
                                            const Text('Моя команда',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.blue)),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 8),
                                        color: Colors.red.withOpacity(0.15),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.groups,
                                                color: Colors.red, size: 18),
                                            const SizedBox(width: 4),
                                            const Text('Соперник',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.red)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  TableRow(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        child: const Text('Игры в среднем',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w500)),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        color: Colors.blue.withOpacity(0.08),
                                        child: Text('$myTeamGames',
                                            textAlign: TextAlign.center),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        color: Colors.red.withOpacity(0.08),
                                        child: Text('$enemyTeamGames',
                                            textAlign: TextAlign.center),
                                      ),
                                    ],
                                  ),
                                  TableRow(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        child: const Text('Побед',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w500)),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        color: Colors.blue.withOpacity(0.08),
                                        child: RichText(
                                          textAlign: TextAlign.center,
                                          text: TextSpan(
                                            style: const TextStyle(
                                                color: Colors.black),
                                            children: [
                                              TextSpan(text: '$myTeamWins '),
                                              TextSpan(
                                                text:
                                                    '(${(myTeamWinrate * 100).toStringAsFixed(1)}%)',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.blue),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        color: Colors.red.withOpacity(0.08),
                                        child: RichText(
                                          textAlign: TextAlign.center,
                                          text: TextSpan(
                                            style: const TextStyle(
                                                color: Colors.black),
                                            children: [
                                              TextSpan(text: '$enemyTeamWins '),
                                              TextSpan(
                                                text:
                                                    '(${(enemyTeamWinrate * 100).toStringAsFixed(1)}%)',
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.red),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              // Экспандабл: игроки
                              ExpansionTile(
                                tilePadding: EdgeInsets.zero,
                                title: Row(
                                  children: [
                                    Icon(Icons.person,
                                        color: Colors.grey[600], size: 18),
                                    const SizedBox(width: 6),
                                    const Text('Статистика по игрокам',
                                        style: TextStyle(
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                children: [
                                  Row(
                                    children: [
                                      // Моя команда
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(myTeamName,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.blue)),
                                            const SizedBox(height: 4),
                                            Table(
                                              columnWidths: const {
                                                0: FlexColumnWidth(2),
                                                1: FlexColumnWidth(2),
                                                2: FlexColumnWidth(2),
                                              },
                                              border: TableBorder.all(
                                                  color: Colors.blue,
                                                  width: 0.5),
                                              children: [
                                                TableRow(
                                                  decoration:
                                                      const BoxDecoration(
                                                          color: Color(
                                                              0xFFE3F2FD)),
                                                  children: [
                                                    Padding(
                                                      padding:
                                                          EdgeInsets.all(4),
                                                      child: Text('Игрок',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold)),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          EdgeInsets.all(4),
                                                      child: Text('Матчей',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold)),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          EdgeInsets.all(4),
                                                      child: Text('Побед %',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold)),
                                                    ),
                                                  ],
                                                ),
                                                ...myTeamPlayers.map((player) {
                                                  final mapStats =
                                                      _playerMapStatsCache[
                                                          player]?[maps[i]];
                                                  final games =
                                                      mapStats?['matches']
                                                              ?.toString() ??
                                                          '-';
                                                  final winrate = mapStats?[
                                                              'winrate'] !=
                                                          null
                                                      ? '${(mapStats!['winrate'] * 100).toStringAsFixed(1)}%'
                                                      : '-';
                                                  return TableRow(
                                                    children: [
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.all(4),
                                                        child: Text(player),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.all(4),
                                                        child: Text(games),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.all(4),
                                                        child: Text(winrate),
                                                      ),
                                                    ],
                                                  );
                                                }),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      // Соперник
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(enemyTeamName,
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.red)),
                                            const SizedBox(height: 4),
                                            Table(
                                              columnWidths: const {
                                                0: FlexColumnWidth(2),
                                                1: FlexColumnWidth(2),
                                                2: FlexColumnWidth(2),
                                              },
                                              border: TableBorder.all(
                                                  color: Colors.red,
                                                  width: 0.5),
                                              children: [
                                                TableRow(
                                                  decoration:
                                                      const BoxDecoration(
                                                          color: Color(
                                                              0xFFFFEBEE)),
                                                  children: [
                                                    Padding(
                                                      padding:
                                                          EdgeInsets.all(4),
                                                      child: Text('Игрок',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold)),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          EdgeInsets.all(4),
                                                      child: Text('Матчей',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold)),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          EdgeInsets.all(4),
                                                      child: Text('Побед %',
                                                          style: TextStyle(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold)),
                                                    ),
                                                  ],
                                                ),
                                                ...enemyTeamPlayers
                                                    .map((player) {
                                                  final mapStats =
                                                      _playerMapStatsCache[
                                                          player]?[maps[i]];
                                                  final games =
                                                      mapStats?['matches']
                                                              ?.toString() ??
                                                          '-';
                                                  final winrate = mapStats?[
                                                              'winrate'] !=
                                                          null
                                                      ? '${(mapStats!['winrate'] * 100).toStringAsFixed(1)}%'
                                                      : '-';
                                                  return TableRow(
                                                    children: [
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.all(4),
                                                        child: Text(player),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.all(4),
                                                        child: Text(games),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            EdgeInsets.all(4),
                                                        child: Text(winrate),
                                                      ),
                                                    ],
                                                  );
                                                }),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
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
                            teamWinrate: myTeamRadarValues.isNotEmpty ? myTeamRadarValues[0] : 0.0,
                            players: const [], // не используем
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Команда соперника
                        Expanded(
                          child: _teamBlock(
                            title: 'Соперник',
                            color: Colors.red,
                            teamWinrate: enemyTeamRadarValues.isNotEmpty ? enemyTeamRadarValues[0] : 0.0,
                            players: const [], // не используем
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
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
