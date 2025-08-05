// Automatic FlutterFlow imports
import 'package:faceitstats/controller/service/faceit_api.dart';
import 'package:faceitstats/controller/service/saved_data.dart';

import '../../../model/schema/structs/index.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart';
// Begin custom action code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

Future firstInit() async {
  SavedData.friends = await FaceitApi.getFriendsInfo();
}
