import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:faceitstats/controller/match_details_controller.dart';

class MatchDetailsPage extends StatefulWidget {
  const MatchDetailsPage({super.key});

  static String routeName = 'MatchDetailsPage';
  static String routePath = '/matchDetailsPage';

  @override
  State<MatchDetailsPage> createState() => _MatchDetailsPageState();
}

class _MatchDetailsPageState extends State<MatchDetailsPage> {
  late MatchDetailsController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MatchDetailsController();
    _controller.loadMatchDetails();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Детали матча'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              context.pushNamed('DashboardPage');
            },
          ),
        ),
        body: Consumer<MatchDetailsController>(
          builder: (context, controller, child) {
            if (controller.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.error != null) {
              return Center(child: Text('Ошибка: \n ${controller.error}'));
            }

            if (controller.matchDetails == null) {
              return const Center(child: Text('Нет данных о матче'));
            }

            final teamsInfo = controller.getTeamsInfo();
            final radarValues = controller.getRadarValues();
            final myTeamRadarValues = radarValues['myTeam'] as List<double>;
            final enemyTeamRadarValues = radarValues['enemyTeam'] as List<double>;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Название матча
                  Text(
                    controller.getMatchName(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    controller.getMatchStatus(),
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
                            RadarChartTitle(text: controller.maps[index]),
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
                  // Карты с детальной статистикой
                  ...controller.maps.map((mapName) => _buildMapCard(
                    context,
                    controller,
                    mapName,
                    teamsInfo,
                  )),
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
                          players: const [],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Команда соперника
                      Expanded(
                        child: _teamBlock(
                          title: 'Соперник',
                          color: Colors.red,
                          teamWinrate: enemyTeamRadarValues.isNotEmpty ? enemyTeamRadarValues[0] : 0.0,
                          players: const [],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMapCard(
    BuildContext context,
    MatchDetailsController controller,
    String mapName,
    Map<String, dynamic> teamsInfo,
  ) {
    final myTeamPlayers = teamsInfo['myTeamPlayers'] as List<String>;
    final enemyTeamPlayers = teamsInfo['enemyTeamPlayers'] as List<String>;
    final myTeamName = teamsInfo['myTeamName'] as String;
    final enemyTeamName = teamsInfo['enemyTeamName'] as String;

    final myTeamStats = controller.getTeamStatsForMap(mapName, myTeamPlayers);
    final enemyTeamStats = controller.getTeamStatsForMap(mapName, enemyTeamPlayers);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.map, color: Colors.grey[700], size: 20),
              const SizedBox(width: 6),
              Text(
                mapName,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Table(
            border: TableBorder.all(color: Colors.grey.shade300, width: 1),
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(3),
              2: FlexColumnWidth(3),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(color: Colors.grey[100]),
                children: [
                  const SizedBox(),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    color: Colors.blue.withOpacity(0.15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.groups, color: Colors.blue, size: 18),
                        const SizedBox(width: 4),
                        const Text('Моя команда',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.blue)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    color: Colors.red.withOpacity(0.15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.groups, color: Colors.red, size: 18),
                        const SizedBox(width: 4),
                        const Text('Соперник',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.red)),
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
                        style: TextStyle(fontWeight: FontWeight.w500)),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.blue.withOpacity(0.08),
                    child: Text('${myTeamStats['games']}',
                        textAlign: TextAlign.center),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.red.withOpacity(0.08),
                    child: Text('${enemyTeamStats['games']}',
                        textAlign: TextAlign.center),
                  ),
                ],
              ),
              TableRow(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    child: const Text('Побед',
                        style: TextStyle(fontWeight: FontWeight.w500)),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.blue.withOpacity(0.08),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(color: Colors.black),
                        children: [
                          TextSpan(text: '${myTeamStats['wins']} '),
                          TextSpan(
                            text: '(${(myTeamStats['winrate'] * 100).toStringAsFixed(1)}%)',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.blue),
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
                        style: const TextStyle(color: Colors.black),
                        children: [
                          TextSpan(text: '${enemyTeamStats['wins']} '),
                          TextSpan(
                            text: '(${(enemyTeamStats['winrate'] * 100).toStringAsFixed(1)}%)',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.red),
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
                Icon(Icons.person, color: Colors.grey[600], size: 18),
                const SizedBox(width: 6),
                const Text('Статистика по игрокам',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            children: [
              Row(
                children: [
                  // Моя команда
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(myTeamName,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.blue)),
                        const SizedBox(height: 4),
                        _buildPlayersTable(
                          context,
                          controller,
                          myTeamPlayers,
                          mapName,
                          Colors.blue,
                          const Color(0xFFE3F2FD),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Соперник
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(enemyTeamName,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.red)),
                        const SizedBox(height: 4),
                        _buildPlayersTable(
                          context,
                          controller,
                          enemyTeamPlayers,
                          mapName,
                          Colors.red,
                          const Color(0xFFFFEBEE),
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
  }

  Widget _buildPlayersTable(
    BuildContext context,
    MatchDetailsController controller,
    List<String> players,
    String mapName,
    Color borderColor,
    Color headerColor,
  ) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(2),
      },
      border: TableBorder.all(color: borderColor, width: 0.5),
      children: [
        TableRow(
          decoration: BoxDecoration(color: headerColor),
          children: [
            Padding(
              padding: EdgeInsets.all(4),
              child: Text('Игрок',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: EdgeInsets.all(4),
              child: Text('Матчей',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Padding(
              padding: EdgeInsets.all(4),
              child: Text('Побед %',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        ...players.map((player) {
          final playerStats = controller.getPlayerStatsForMap(player, mapName);
          final games = playerStats?['games'] ?? '-';
          final winrate = playerStats?['winrate'] ?? '-';
          
          return TableRow(
            children: [
              Padding(
                padding: EdgeInsets.all(4),
                child: Text(player),
              ),
              Padding(
                padding: EdgeInsets.all(4),
                child: Text(games),
              ),
              Padding(
                padding: EdgeInsets.all(4),
                child: Text(winrate),
              ),
            ],
          );
        }),
      ],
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