import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// المفضلة محفوظة على الموبايل نفسه.
class Favorites {
  static const _key = 'favorite_apartments';
  static final ids = ValueNotifier<Set<String>>({});

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    ids.value = (prefs.getStringList(_key) ?? []).toSet();
  }

  static Future<void> toggle(String id) async {
    final next = {...ids.value};
    if (!next.remove(id)) next.add(id);
    ids.value = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, next.toList());
  }
}
