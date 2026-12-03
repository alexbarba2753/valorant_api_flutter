// Modelos de datos para la API de Valorant y persistencia de favoritos (R6 y R7).

enum ValorantCategory {
  agents,
  maps,
  skins,
  favorites;

  String get apiKey => name;

  String get label {
    switch (this) {
      case ValorantCategory.agents:
        return 'Agentes';
      case ValorantCategory.maps:
        return 'Mapas';
      case ValorantCategory.skins:
        return 'Skins';
      case ValorantCategory.favorites:
        return 'Favoritos';
    }
  }
}

class AgentRole {
  final String uuid;
  final String displayName;
  final String description;
  final String? displayIcon;

  const AgentRole({
    required this.uuid,
    required this.displayName,
    required this.description,
    this.displayIcon,
  });

  factory AgentRole.fromJson(Map<String, dynamic> json) {
    return AgentRole(
      uuid: (json['uuid'] ?? '').toString(),
      displayName: (json['displayName'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      displayIcon: json['displayIcon'] as String?,
    );
  }
}

class AgentAbility {
  final String slot;
  final String displayName;
  final String description;
  final String? displayIcon;

  const AgentAbility({
    required this.slot,
    required this.displayName,
    required this.description,
    this.displayIcon,
  });

  factory AgentAbility.fromJson(Map<String, dynamic> json) {
    return AgentAbility(
      slot: (json['slot'] ?? '').toString(),
      displayName: (json['displayName'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      displayIcon: json['displayIcon'] as String?,
    );
  }
}

class Agent {
  final String uuid;
  final String displayName;
  final String description;
  final String? developerName;
  final String? displayIcon;
  final String? fullPortrait;
  final bool isPlayableCharacter;
  final AgentRole? role;
  final List<AgentAbility> abilities;

  const Agent({
    required this.uuid,
    required this.displayName,
    required this.description,
    this.developerName,
    this.displayIcon,
    this.fullPortrait,
    required this.isPlayableCharacter,
    this.role,
    this.abilities = const [],
  });

  factory Agent.fromJson(Map<String, dynamic> json) {
    final roleJson = json['role'];
    final abilitiesJson = json['abilities'] as List<dynamic>? ?? [];

    return Agent(
      uuid: (json['uuid'] ?? '').toString(),
      displayName: (json['displayName'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      developerName: json['developerName'] as String?,
      displayIcon: json['displayIcon'] as String?,
      fullPortrait: json['fullPortrait'] as String?,
      isPlayableCharacter: json['isPlayableCharacter'] == true,
      role: roleJson is Map<String, dynamic> ? AgentRole.fromJson(roleJson) : null,
      abilities: abilitiesJson
          .whereType<Map<String, dynamic>>()
          .map(AgentAbility.fromJson)
          .where((ab) => ab.displayName.isNotEmpty)
          .toList(),
    );
  }
}

class ValorantMap {
  final String uuid;
  final String displayName;
  final String? narrativeDescription;
  final String? tacticalDescription;
  final String? coordinates;
  final String? displayIcon;
  final String? listViewIcon;
  final String? splash;

  const ValorantMap({
    required this.uuid,
    required this.displayName,
    this.narrativeDescription,
    this.tacticalDescription,
    this.coordinates,
    this.displayIcon,
    this.listViewIcon,
    this.splash,
  });

  factory ValorantMap.fromJson(Map<String, dynamic> json) {
    return ValorantMap(
      uuid: (json['uuid'] ?? '').toString(),
      displayName: (json['displayName'] ?? '').toString(),
      narrativeDescription: json['narrativeDescription'] as String?,
      tacticalDescription: json['tacticalDescription'] as String?,
      coordinates: json['coordinates'] as String?,
      displayIcon: json['displayIcon'] as String?,
      listViewIcon: json['listViewIcon'] as String?,
      splash: json['splash'] as String?,
    );
  }
}

class SkinChroma {
  final String uuid;
  final String displayName;
  final String? displayIcon;
  final String? fullRender;

  const SkinChroma({
    required this.uuid,
    required this.displayName,
    this.displayIcon,
    this.fullRender,
  });

  factory SkinChroma.fromJson(Map<String, dynamic> json) {
    return SkinChroma(
      uuid: (json['uuid'] ?? '').toString(),
      displayName: (json['displayName'] ?? '').toString(),
      displayIcon: json['displayIcon'] as String?,
      fullRender: json['fullRender'] as String?,
    );
  }
}

class SkinLevel {
  final String uuid;
  final String displayName;
  final String? levelItem;
  final String? displayIcon;

  const SkinLevel({
    required this.uuid,
    required this.displayName,
    this.levelItem,
    this.displayIcon,
  });

  factory SkinLevel.fromJson(Map<String, dynamic> json) {
    return SkinLevel(
      uuid: (json['uuid'] ?? '').toString(),
      displayName: (json['displayName'] ?? '').toString(),
      levelItem: json['levelItem'] as String?,
      displayIcon: json['displayIcon'] as String?,
    );
  }
}

class WeaponSkin {
  final String uuid;
  final String displayName;
  final String? themeUuid;
  final String? contentTierUuid;
  final String? displayIcon;
  final String? wallpaper;
  final List<SkinChroma> chromas;
  final List<SkinLevel> levels;

  const WeaponSkin({
    required this.uuid,
    required this.displayName,
    this.themeUuid,
    this.contentTierUuid,
    this.displayIcon,
    this.wallpaper,
    this.chromas = const [],
    this.levels = const [],
  });

  factory WeaponSkin.fromJson(Map<String, dynamic> json) {
    final chromasJson = json['chromas'] as List<dynamic>? ?? [];
    final levelsJson = json['levels'] as List<dynamic>? ?? [];

    return WeaponSkin(
      uuid: (json['uuid'] ?? '').toString(),
      displayName: (json['displayName'] ?? '').toString(),
      themeUuid: json['themeUuid'] as String?,
      contentTierUuid: json['contentTierUuid'] as String?,
      displayIcon: json['displayIcon'] as String?,
      wallpaper: json['wallpaper'] as String?,
      chromas: chromasJson
          .whereType<Map<String, dynamic>>()
          .map(SkinChroma.fromJson)
          .toList(),
      levels: levelsJson
          .whereType<Map<String, dynamic>>()
          .map(SkinLevel.fromJson)
          .toList(),
    );
  }
}

class FavoriteItem {
  final String uuid;
  final String category; // 'agents' | 'maps' | 'skins'
  final String displayName;
  final String? subtitle;
  final String? imageUrl;
  final String? extraInfo;

  const FavoriteItem({
    required this.uuid,
    required this.category,
    required this.displayName,
    this.subtitle,
    this.imageUrl,
    this.extraInfo,
  });

  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    return FavoriteItem(
      uuid: (json['uuid'] ?? '').toString(),
      category: (json['category'] ?? 'agents').toString(),
      displayName: (json['displayName'] ?? '').toString(),
      subtitle: json['subtitle'] as String?,
      imageUrl: json['imageUrl'] as String?,
      extraInfo: json['extraInfo'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'category': category,
      'displayName': displayName,
      'subtitle': subtitle,
      'imageUrl': imageUrl,
      'extraInfo': extraInfo,
    };
  }
}
