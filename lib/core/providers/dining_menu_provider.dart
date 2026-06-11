import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/dining_menu_model.dart';

/// Provider to load and parse the In-Room Dining menu from JSON asset
final diningMenuProvider = FutureProvider<DiningMenu>((ref) async {
  final jsonString = await rootBundle.loadString('assets/uppuveli_menu.json');
  final Map<String, dynamic> jsonMap = json.decode(jsonString);
  return DiningMenu.fromJson(jsonMap);
});
