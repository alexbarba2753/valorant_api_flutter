import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/valorant_models.dart';

/// Servicio de persistencia local de favoritos con SharedPreferences (R6).
class FavoritesService {
  FavoritesService._();

  static final FavoritesService instance = FavoritesService._();

  static const String _storageKey = 'valorant_favorites';
  final Set<String> _favoriteIds = <String>{};

  /// Refresca el conjunto de UUIDs en memoria para verificaciones instantáneas O(1).
  Future<void> refreshCache() async {
    final list = await getFavorites();
    _favoriteIds
      ..clear()
      ..addAll(list.map((item) => item.uuid));
  }

  /// Recupera todos los favoritos persistidos en el dispositivo.
  Future<List<FavoriteItem>> getFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) {
        return [];
      }
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return [];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(FavoriteItem.fromJson)
          .toList();
    } catch (e) {
      debugPrint('[FavoritesService] Error al leer favoritos: $e');
      return [];
    }
  }

  /// Comprueba de forma síncrona si un UUID está guardado en favoritos.
  bool isFavorite(String uuid) => _favoriteIds.contains(uuid);

  /// Alterna un elemento entre guardado y no guardado.
  /// Devuelve `true` si se agregó, `false` si se eliminó.
  Future<bool> toggleFavorite(FavoriteItem item) async {
    final list = await getFavorites();
    final index = list.indexWhere((fav) => fav.uuid == item.uuid);

    final bool isAdded;
    if (index >= 0) {
      list.removeAt(index);
      _favoriteIds.remove(item.uuid);
      isAdded = false;
    } else {
      list.insert(0, item);
      _favoriteIds.add(item.uuid);
      isAdded = true;
    }

    await _saveList(list);
    return isAdded;
  }

  /// Elimina un favorito por su UUID.
  Future<void> removeFavorite(String uuid) async {
    final list = await getFavorites();
    list.removeWhere((fav) => fav.uuid == uuid);
    _favoriteIds.remove(uuid);
    await _saveList(list);
  }

  Future<void> _saveList(List<FavoriteItem> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(list.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
