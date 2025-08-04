// ignore_for_file: unnecessary_getters_setters

import '/backend/schema/util/schema_util.dart';
import '/backend/schema/enums/enums.dart';

import 'index.dart';
import '/flutter_flow/flutter_flow_util.dart';

class PlayerInfoStruct extends BaseStruct {
  PlayerInfoStruct({
    String? id,
    String? nick,
    int? lvl,
    int? elo,
    int? matches,
    double? winRate,
    double? kd,
    double? adr,
  })  : _id = id,
        _nick = nick,
        _lvl = lvl,
        _elo = elo,
        _matches = matches,
        _winRate = winRate,
        _kd = kd,
        this._adr = adr;

  // "id" field.
  String? _id;
  String get id => _id ?? '';
  set id(String? val) => _id = val;

  bool hasId() => _id != null;

  // "nick" field.
  String? _nick;
  String get nick => _nick ?? '';
  set nick(String? val) => _nick = val;

  bool hasNick() => _nick != null;

  // "lvl" field.
  int? _lvl;
  int get lvl => _lvl ?? 0;
  set lvl(int? val) => _lvl = val;

  void incrementLvl(int amount) => lvl = lvl + amount;

  bool hasLvl() => _lvl != null;

  // "ELO" field.
  int? _elo;
  int get elo => _elo ?? 0;
  set elo(int? val) => _elo = val;

  void incrementElo(int amount) => elo = elo + amount;

  bool hasElo() => _elo != null;

  // "Matches" field.
  int? _matches;
  int get matches => _matches ?? 0;
  set matches(int? val) => _matches = val;

  void incrementMatches(int amount) => matches = matches + amount;

  bool hasMatches() => _matches != null;

  // "WinRate" field.
  double? _winRate;
  double get winRate => _winRate ?? 0.0;
  set winRate(double? val) => _winRate = val;

  void incrementWinRate(double amount) => winRate = winRate + amount;

  bool hasWinRate() => _winRate != null;

  // "KD" field.
  double? _kd;
  double get kd => _kd ?? 0.0;
  set kd(double? val) => _kd = val;

  void incrementKd(double amount) => kd = kd + amount;

  bool hasKd() => _kd != null;

  // "AverageKills" field.
  double? _adr;
  double get adr => _adr ?? 0.0;
  set adr(double? val) => _adr = val;

  void incrementAverageKills(double amount) =>
      adr = adr + amount;

  bool hasAverageKills() => _adr != null;

  static PlayerInfoStruct fromMap(Map<String, dynamic> data) =>
      PlayerInfoStruct(
        nick: data['nick'] as String?,
        lvl: castToType<int>(data['lvl']),
        elo: castToType<int>(data['ELO']),
        matches: castToType<int>(data['Matches']),
        winRate: castToType<double>(data['WinRate']),
        kd: castToType<double>(data['KD']),
        adr: castToType<double>(data['AverageKills']),
      );

  static PlayerInfoStruct? maybeFromMap(dynamic data) => data is Map
      ? PlayerInfoStruct.fromMap(data.cast<String, dynamic>())
      : null;

  Map<String, dynamic> toMap() => {
        'nick': _nick,
        'lvl': _lvl,
        'ELO': _elo,
        'Matches': _matches,
        'WinRate': _winRate,
        'KD': _kd,
        'AverageKills': _adr,
      }.withoutNulls;

  @override
  Map<String, dynamic> toSerializableMap() => {
        'nick': serializeParam(
          _nick,
          ParamType.String,
        ),
        'lvl': serializeParam(
          _lvl,
          ParamType.int,
        ),
        'ELO': serializeParam(
          _elo,
          ParamType.int,
        ),
        'Matches': serializeParam(
          _matches,
          ParamType.int,
        ),
        'WinRate': serializeParam(
          _winRate,
          ParamType.double,
        ),
        'KD': serializeParam(
          _kd,
          ParamType.double,
        ),
        'AverageKills': serializeParam(
          _adr,
          ParamType.double,
        ),
      }.withoutNulls;

  static PlayerInfoStruct fromSerializableMap(Map<String, dynamic> data) =>
      PlayerInfoStruct(
        nick: deserializeParam(
          data['nick'],
          ParamType.String,
          false,
        ),
        lvl: deserializeParam(
          data['lvl'],
          ParamType.int,
          false,
        ),
        elo: deserializeParam(
          data['ELO'],
          ParamType.int,
          false,
        ),
        matches: deserializeParam(
          data['Matches'],
          ParamType.int,
          false,
        ),
        winRate: deserializeParam(
          data['WinRate'],
          ParamType.double,
          false,
        ),
        kd: deserializeParam(
          data['KD'],
          ParamType.double,
          false,
        ),
        adr: deserializeParam(
          data['AverageKills'],
          ParamType.double,
          false,
        ),
      );

  @override
  String toString() => 'PlayerInfoStruct(${toMap()})';

  @override
  bool operator ==(Object other) {
    return other is PlayerInfoStruct &&
        nick == other.nick &&
        lvl == other.lvl &&
        elo == other.elo &&
        matches == other.matches &&
        winRate == other.winRate &&
        kd == other.kd &&
        adr == other.adr;
  }

  @override
  int get hashCode => const ListEquality()
      .hash([nick, lvl, elo, matches, winRate, kd, adr]);
}

PlayerInfoStruct createPlayerInfoStruct({
  String? nick,
  int? lvl,
  int? elo,
  int? matches,
  double? winRate,
  double? kd,
  double? averageKills,
}) =>
    PlayerInfoStruct(
      nick: nick,
      lvl: lvl,
      elo: elo,
      matches: matches,
      winRate: winRate,
      kd: kd,
      adr: averageKills,
    );
