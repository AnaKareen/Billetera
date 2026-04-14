import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/card_model.dart';

class StorageService {
  static const _cardsKey = 'wallet_cards';

  static Future<List<CardModel>> loadCards() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_cardsKey);
    if (raw == null) return [];
    final List decoded = jsonDecode(raw);
    return decoded.map((e) => CardModel.fromJson(e)).toList();
  }

  static Future<void> saveCards(List<CardModel> cards) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(cards.map((c) => c.toJson()).toList());
    await prefs.setString(_cardsKey, encoded);
  }
}
