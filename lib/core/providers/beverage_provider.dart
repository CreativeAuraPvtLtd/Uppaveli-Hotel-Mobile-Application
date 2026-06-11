import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/beverage_menu_model.dart';

final beverageMenuProvider = FutureProvider<BeverageMenu>((ref) async {
  final jsonString =
      await rootBundle.loadString('assets/beverage_menu_data.json');
  final Map<String, dynamic> jsonMap = json.decode(jsonString);
  return BeverageMenu.fromJson(jsonMap);
});
