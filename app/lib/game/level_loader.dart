import 'dart:convert';

import 'package:flutter/services.dart';

import 'difficulty.dart';
import 'level.dart';

Future<Level> loadLevel(String id, Difficulty difficulty) async {
  final text = await rootBundle.loadString('assets/levels/$id.json');
  return Level.fromJson(jsonDecode(text) as Map<String, dynamic>, difficulty);
}
