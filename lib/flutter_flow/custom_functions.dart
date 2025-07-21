import 'dart:convert';
import 'dart:math' as math;

import 'package:faceitstats/service/saved_data.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'lat_lng.dart';
import 'place.dart';
import 'uploaded_file.dart';
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';

List<PlayerInfoStruct> getFriendsInfo(SortedBy sortBy) {
  List<PlayerInfoStruct> sortedList =
      List.from(SavedData.friends); // копируем список

  sortedList.sort((a, b) {
    switch (sortBy) {
      case SortedBy.lvl:
        return (b.elo ?? 0).compareTo(a.elo ?? 0);
      case SortedBy.ELO:
        return (b.elo ?? 0).compareTo(a.elo ?? 0);
      case SortedBy.Matches:
        return (b.matches ?? 0).compareTo(a.matches ?? 0);
      case SortedBy.WinRate:
        return (b.winRate ?? 0).compareTo(a.winRate ?? 0);
      case SortedBy.KD:
        return (b.kd ?? 0).compareTo(a.kd ?? 0);
      case SortedBy.AverageKills:
        return (b.averageKills ?? 0).compareTo(a.averageKills ?? 0);
    }
  });

  return sortedList;
}

String makePercent(double percentDouble) {
  return '${(percentDouble * 100).round()}%';
}
