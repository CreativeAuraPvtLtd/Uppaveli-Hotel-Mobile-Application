import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/spa_menu_model.dart';

final spaMenuProvider = FutureProvider<SpaMenu>((ref) async {
  final jsonString = await rootBundle.loadString('assets/spa_menu_data.json');
  final Map<String, dynamic> jsonMap = json.decode(jsonString);
  return SpaMenu.fromJson(jsonMap);
});
