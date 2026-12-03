import 'package:flutter/material.dart';
import '../models/valorant_models.dart';
import '../theme/valorant_theme.dart';
import 'state_views.dart';

/// Tarjeta estilizada multi-categoría replicando el diseño de ValorantAPI Ionic (R1 y R6).
class ValorantCard extends StatelessWidget {
  final Object item;
  final ValorantCategory category;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const ValorantCard({
    super.key,
    required this.item,
    required this.category,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: ValorantTheme.surfaceCard,
        borderRadius: BorderRadius.circular(10),
        border: const Border(
          left: BorderSide(color: ValorantTheme.primaryRed, width: 4),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x59000000),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(6),
          bottomLeft: Radius.circular(6),
          topRight: Radius.circular(10),
          bottomRight: Radius.circular(10),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildContent(),
                  ],
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: const Color(0xBF0F1923),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onToggleFavorite,
                      child: SizedBox(
                        width: 38,
                        height: 38,
                        child: Icon(
                          isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
                          color: isFavorite
                              ? ValorantTheme.starGold
                              : ValorantTheme.starInactive,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (category == ValorantCategory.agents && item is Agent) {
      return _buildAgentCard(item as Agent);
    }
    if (category == ValorantCategory.maps && item is ValorantMap) {
      return _buildMapCard(item as ValorantMap);
    }
    if (category == ValorantCategory.skins && item is WeaponSkin) {
      return _buildSkinCard(item as WeaponSkin);
    }
    if (category == ValorantCategory.favorites && item is FavoriteItem) {
      return _buildFavoriteCard(item as FavoriteItem);
    }
    return const SizedBox.shrink();
  }

  Widget _buildAgentCard(Agent agent) {
    final roleName = agent.role?.displayName ?? 'Agente';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 200,
          color: ValorantTheme.imageBoxDark,
          child: ValorantNetworkImage(
            url: agent.fullPortrait ?? agent.displayIcon,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CategoryBadge(label: roleName),
              const SizedBox(height: 6),
              Text(
                agent.displayName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: ValorantTheme.textSecondary,
                  ),
                  children: [
                    const TextSpan(
                      text: 'Rol: ',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: agent.role?.displayName ?? 'Sin rol asignado'),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                agent.description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ValorantTheme.textBody,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              if (agent.abilities.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Divider(color: Color(0x14FFFFFF), height: 1),
                const SizedBox(height: 8),
                const Text(
                  'HABILIDADES:',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: ValorantTheme.primaryRed,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: agent.abilities
                      .map(
                        (ab) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: ValorantTheme.surfaceChip,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: const Color(0x4DFF4655),
                            ),
                          ),
                          child: Text(
                            ab.displayName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMapCard(ValorantMap map) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 170,
          color: ValorantTheme.imageBoxDark,
          child: ValorantNetworkImage(
            url: map.splash ?? map.displayIcon,
            fit: BoxFit.cover,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                map.displayName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 3),
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: ValorantTheme.textSecondary,
                  ),
                  children: [
                    const TextSpan(
                      text: 'Coordenadas: ',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text: (map.coordinates != null && map.coordinates!.isNotEmpty)
                          ? map.coordinates!
                          : 'Coordenadas clasificadas',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _AttributeLine(
                label: 'Sector táctico:',
                value: (map.tacticalDescription != null &&
                        map.tacticalDescription!.isNotEmpty)
                    ? map.tacticalDescription!
                    : 'Área de operaciones',
              ),
              if (map.narrativeDescription != null &&
                  map.narrativeDescription!.isNotEmpty) ...[
                const SizedBox(height: 6),
                _AttributeLine(
                  label: 'Descripción:',
                  value: map.narrativeDescription!,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSkinCard(WeaponSkin skin) {
    final chromasCount = skin.chromas.isNotEmpty ? skin.chromas.length : 1;
    final levelsCount = skin.levels.isNotEmpty ? skin.levels.length : 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 150,
          color: ValorantTheme.imageBoxDark,
          padding: const EdgeInsets.all(14),
          child: ValorantNetworkImage(
            url: skin.displayIcon,
            fit: BoxFit.contain,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                skin.displayName,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Aspecto de Arma',
                style: TextStyle(
                  fontSize: 13.5,
                  color: ValorantTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              _AttributeLine(
                label: 'Variantes (Cromas):',
                value: '$chromasCount variantes',
              ),
              const SizedBox(height: 4),
              _AttributeLine(
                label: 'Niveles de mejora:',
                value: '$levelsCount niveles',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFavoriteCard(FavoriteItem fav) {
    final double boxHeight = switch (fav.category) {
      'maps' => 170,
      'skins' => 150,
      _ => 200,
    };
    final BoxFit boxFit =
        fav.category == 'skins' ? BoxFit.contain : BoxFit.cover;
    final Alignment alignment =
        fav.category == 'agents' ? Alignment.topCenter : Alignment.center;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: boxHeight,
          color: ValorantTheme.imageBoxDark,
          padding: fav.category == 'skins'
              ? const EdgeInsets.all(14)
              : EdgeInsets.zero,
          child: ValorantNetworkImage(
            url: fav.imageUrl,
            fit: boxFit,
            alignment: alignment,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CategoryBadge(label: _favoriteCategoryLabel(fav.category)),
              const SizedBox(height: 6),
              Text(
                fav.displayName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.4,
                ),
              ),
              if (fav.subtitle != null && fav.subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  fav.subtitle!,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: ValorantTheme.textSecondary,
                  ),
                ),
              ],
              if (fav.extraInfo != null && fav.extraInfo!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  fav.extraInfo!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ValorantTheme.textBody,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _favoriteCategoryLabel(String category) {
    switch (category) {
      case 'agents':
        return 'AGENTE';
      case 'maps':
        return 'MAPA';
      case 'skins':
        return 'SKIN';
      default:
        return category.toUpperCase();
    }
  }
}

class _CategoryBadge extends StatelessWidget {
  final String label;

  const _CategoryBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: ValorantTheme.primaryRed,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _AttributeLine extends StatelessWidget {
  final String label;
  final String value;

  const _AttributeLine({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          color: ValorantTheme.textBody,
          fontSize: 14,
          height: 1.4,
        ),
        children: [
          TextSpan(
            text: '$label ',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }
}
