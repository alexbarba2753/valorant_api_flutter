import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/valorant_models.dart';

class ValorantApiException implements Exception {
  final String message;
  final bool isNetworkError;
  final int? statusCode;

  const ValorantApiException(
    this.message, {
    this.isNetworkError = false,
    this.statusCode,
  });

  @override
  String toString() => message;
}

/// Servicio HTTP para consumir la API pública de Valorant en español (R7).
class ValorantService {
  static const String _baseUrl = 'https://valorant-api.com/v1';
  static const String _language = 'es-MX';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;
  List<WeaponSkin>? _cachedSkins;

  ValorantService({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _getJson(String path, [Map<String, String>? query]) async {
    final params = <String, String>{
      'language': _language,
      ...?query,
    };
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: params);

    try {
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw ValorantApiException(
          'Ocurrió un error al cargar la información (HTTP ${response.statusCode}). Intenta de nuevo.',
          isNetworkError: false,
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const ValorantApiException(
          'Formato de respuesta inesperado del servidor de Valorant.',
        );
      }
      return decoded;
    } on ValorantApiException {
      rethrow;
    } on TimeoutException {
      throw const ValorantApiException(
        'Error de red: Tiempo de espera agotado al conectar con el servidor de Valorant. Revisa tu conexión.',
        isNetworkError: true,
      );
    } on http.ClientException {
      throw const ValorantApiException(
        'Error de red: No se pudo conectar con el servidor de Valorant. Revisa tu conexión.',
        isNetworkError: true,
      );
    } catch (e) {
      final errorText = e.toString().toLowerCase();
      final isNetwork = errorText.contains('socketexception') ||
          errorText.contains('failed host lookup') ||
          errorText.contains('network') ||
          errorText.contains('connection');

      debugPrint('[ValorantService] Error en $uri: $e');
      throw ValorantApiException(
        isNetwork
            ? 'Error de red: No se pudo conectar con el servidor de Valorant. Revisa tu conexión.'
            : 'Ocurrió un error al cargar la información. Intenta de nuevo.',
        isNetworkError: isNetwork,
      );
    }
  }

  /// Obtiene la lista de agentes jugables en español.
  Future<List<Agent>> getAgents() async {
    final json = await _getJson('/agents', {'isPlayableCharacter': 'true'});
    final List<dynamic> data = json['data'] as List<dynamic>? ?? [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(Agent.fromJson)
        .where((agent) => agent.isPlayableCharacter)
        .toList();
  }

  /// Obtiene un agente específico por su UUID.
  Future<Agent> getAgentById(String agentUuid) async {
    final json = await _getJson('/agents/$agentUuid');
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const ValorantApiException('Agente no encontrado en el catálogo.');
    }
    return Agent.fromJson(data);
  }

  /// Obtiene la lista de mapas en español.
  Future<List<ValorantMap>> getMaps() async {
    final json = await _getJson('/maps');
    final List<dynamic> data = json['data'] as List<dynamic>? ?? [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(ValorantMap.fromJson)
        .toList();
  }

  /// Obtiene un mapa específico por su UUID.
  Future<ValorantMap> getMapById(String mapUuid) async {
    final json = await _getJson('/maps/$mapUuid');
    final data = json['data'];
    if (data is! Map<String, dynamic>) {
      throw const ValorantApiException('Mapa no encontrado en el catálogo.');
    }
    return ValorantMap.fromJson(data);
  }

  /// Obtiene la lista de skins de armas, filtrando aquellas con imagen válida y excluyendo las estándar.
  Future<List<WeaponSkin>> getSkins({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedSkins != null && _cachedSkins!.isNotEmpty) {
      return _cachedSkins!;
    }

    final json = await _getJson('/weapons/skins');
    final List<dynamic> data = json['data'] as List<dynamic>? ?? [];
    final skins = data
        .whereType<Map<String, dynamic>>()
        .map(WeaponSkin.fromJson)
        .where((skin) {
          final hasIcon = skin.displayIcon != null && skin.displayIcon!.isNotEmpty;
          final lowerName = skin.displayName.toLowerCase();
          final isStandard =
              lowerName.contains('standard') || lowerName.contains('estándar');
          return hasIcon && !isStandard;
        })
        .toList();

    _cachedSkins = skins;
    return skins;
  }

  /// Obtiene una skin de arma por su UUID (primero desde el endpoint directo y con respaldo al catálogo).
  Future<WeaponSkin?> getSkinById(String skinUuid) async {
    try {
      final json = await _getJson('/weapons/skins/$skinUuid');
      final data = json['data'];
      if (data is Map<String, dynamic>) {
        return WeaponSkin.fromJson(data);
      }
    } catch (_) {
      // Fallback al catálogo filtrado en caso de que el endpoint directo falle
    }

    final skins = await getSkins();
    for (final skin in skins) {
      if (skin.uuid == skinUuid) {
        return skin;
      }
    }
    return null;
  }
}
