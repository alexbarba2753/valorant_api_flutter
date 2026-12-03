import 'package:flutter/material.dart';
import '../models/valorant_models.dart';
import '../services/favorites_service.dart';
import '../services/valorant_service.dart';
import '../theme/valorant_theme.dart';
import '../widgets/state_views.dart';

/// Pantalla de detalle por categoría y UUID (R4, R5, R6).
class ValorantDetailScreen extends StatefulWidget {
  final String category; // 'agents' | 'maps' | 'skins'
  final String id;
  final ValorantService? valorantService;
  final FavoritesService? favoritesService;

  const ValorantDetailScreen({
    super.key,
    required this.category,
    required this.id,
    this.valorantService,
    this.favoritesService,
  });

  @override
  State<ValorantDetailScreen> createState() => _ValorantDetailScreenState();
}

class _ValorantDetailScreenState extends State<ValorantDetailScreen> {
  late final ValorantService _valorantService;
  late final FavoritesService _favoritesService;

  Object? _item;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isNetworkError = false;

  @override
  void initState() {
    super.initState();
    _valorantService = widget.valorantService ?? ValorantService();
    _favoritesService = widget.favoritesService ?? FavoritesService.instance;
    _loadDetail();
  }

  String get _categoryTitle {
    switch (widget.category) {
      case 'agents':
        return 'Detalle del Agente';
      case 'maps':
        return 'Detalle del Mapa';
      case 'skins':
        return 'Detalle del Aspecto';
      default:
        return 'Detalle';
    }
  }

  String? get _itemDisplayName {
    final current = _item;
    if (current is Agent) return current.displayName;
    if (current is ValorantMap) return current.displayName;
    if (current is WeaponSkin) return current.displayName;
    return null;
  }

  Future<void> _loadDetail() async {
    if (widget.id.isEmpty) {
      setState(() {
        _errorMessage = 'Identificador no válido.';
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isNetworkError = false;
    });

    try {
      await _favoritesService.refreshCache();
      Object? result;

      if (widget.category == 'agents') {
        result = await _valorantService.getAgentById(widget.id);
      } else if (widget.category == 'maps') {
        result = await _valorantService.getMapById(widget.id);
      } else {
        result = await _valorantService.getSkinById(widget.id);
      }

      if (!mounted) return;
      if (result == null) {
        setState(() {
          _errorMessage = 'Aspecto (skin) no encontrado en el catálogo.';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _item = result;
        _isLoading = false;
      });
    } on ValorantApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isNetworkError = e.isNetworkError;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage =
            'No se pudo obtener el detalle solicitado. Intenta nuevamente.';
        _isNetworkError = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final current = _item;
    if (current == null) return;

    late final FavoriteItem favItem;
    if (current is Agent) {
      favItem = FavoriteItem(
        uuid: widget.id,
        category: 'agents',
        displayName: current.displayName,
        subtitle: current.role?.displayName ?? 'Agente',
        imageUrl: current.fullPortrait ?? current.displayIcon ?? '',
        extraInfo: current.description,
      );
    } else if (current is ValorantMap) {
      favItem = FavoriteItem(
        uuid: widget.id,
        category: 'maps',
        displayName: current.displayName,
        subtitle: current.tacticalDescription ?? current.coordinates ?? 'Mapa',
        imageUrl: current.splash ?? current.displayIcon ?? '',
        extraInfo: current.narrativeDescription ?? '',
      );
    } else if (current is WeaponSkin) {
      favItem = FavoriteItem(
        uuid: widget.id,
        category: 'skins',
        displayName: current.displayName,
        subtitle: 'Aspecto de Arma',
        imageUrl: current.displayIcon ?? current.wallpaper ?? '',
        extraInfo: '',
      );
    } else {
      return;
    }

    final isAdded = await _favoritesService.toggleFavorite(favItem);
    if (!mounted) return;
    setState(() {});

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            isAdded ? '★ Agregado a favoritos' : '☆ Eliminado de favoritos',
          ),
          duration: const Duration(milliseconds: 2200),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isFav = _favoritesService.isFavorite(widget.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(_itemDisplayName ?? _categoryTitle),
        actions: [
          if (_item != null)
            IconButton(
              tooltip: isFav ? 'Quitar de favoritos' : 'Agregar a favoritos',
              onPressed: _toggleFavorite,
              icon: Icon(
                isFav ? Icons.star_rounded : Icons.star_border_rounded,
                color: isFav ? ValorantTheme.starGold : Colors.white,
                size: 26,
              ),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingStateView(
        message: 'Cargando información detallada...',
      );
    }

    if (_errorMessage != null) {
      return ErrorStateView(
        message: _errorMessage!,
        isNetworkError: _isNetworkError,
        onRetry: _loadDetail,
        buttonLabel: 'Reintentar carga',
      );
    }

    final current = _item;
    if (current is Agent) return _buildAgentDetail(current);
    if (current is ValorantMap) return _buildMapDetail(current);
    if (current is WeaponSkin) return _buildSkinDetail(current);
    return const SizedBox.shrink();
  }

  // ======================= DETALLE DE AGENTE =======================
  Widget _buildAgentDetail(Agent agent) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroHeader(
            imageUrl: agent.fullPortrait ?? agent.displayIcon,
            title: agent.displayName,
            fit: BoxFit.contain,
            imagePadding: const EdgeInsets.only(top: 10),
            badge: agent.role != null
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xE6ECE8E1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (agent.role!.displayIcon != null) ...[
                          ColorFiltered(
                            colorFilter: const ColorFilter.mode(
                              ValorantTheme.backgroundDark,
                              BlendMode.srcIn,
                            ),
                            child: ValorantNetworkImage(
                              url: agent.role!.displayIcon,
                              width: 16,
                              height: 16,
                              fit: BoxFit.contain,
                              fallbackIconSize: 14,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          agent.role!.displayName,
                          style: const TextStyle(
                            color: ValorantTheme.backgroundDark,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoCard(
                  title: 'Biografía del Agente',
                  subtitle: (agent.developerName != null &&
                          agent.developerName!.isNotEmpty)
                      ? 'Nombre clave: ${agent.developerName}'
                      : null,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        agent.description,
                        style: const TextStyle(
                          color: ValorantTheme.textPrimary,
                          fontSize: 15,
                          height: 1.5,
                        ),
                      ),
                      if (agent.role != null &&
                          agent.role!.description.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x14FF4655),
                            border: const Border(
                              left: BorderSide(
                                color: ValorantTheme.primaryRed,
                                width: 3,
                              ),
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Rol (${agent.role!.displayName}):',
                                style: const TextStyle(
                                  color: ValorantTheme.primaryRed,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                agent.role!.description,
                                style: const TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 13.5,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (agent.abilities.isNotEmpty) ...[
                  const _SectionTitle(title: 'Habilidades Especiales'),
                  ...agent.abilities.map(_buildAbilityCard),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAbilityCard(AgentAbility ability) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ValorantTheme.surfaceDetailCard,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (ability.displayIcon != null &&
                  ability.displayIcon!.isNotEmpty) ...[
                Container(
                  width: 40,
                  height: 40,
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: ValorantTheme.backgroundDark,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: ValorantNetworkImage(
                    url: ability.displayIcon,
                    fit: BoxFit.contain,
                    fallbackIconSize: 20,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ability.displayName,
                      style: const TextStyle(
                        color: ValorantTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tecla / Slot: ${ability.slot.isNotEmpty ? ability.slot : 'Habilidad'}',
                      style: const TextStyle(
                        color: ValorantTheme.primaryRed,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            ability.description,
            style: const TextStyle(
              color: Color(0xFF9AA4AF),
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  // ======================= DETALLE DE MAPA =======================
  Widget _buildMapDetail(ValorantMap map) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroHeader(
            imageUrl: map.splash ?? map.displayIcon,
            title: map.displayName,
            fit: BoxFit.cover,
            badge: _RedBadge(
              label: (map.tacticalDescription != null &&
                      map.tacticalDescription!.isNotEmpty)
                  ? map.tacticalDescription!
                  : 'Mapa Táctico',
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoCard(
                  title: 'Información Táctica',
                  subtitle:
                      'Coordenadas: ${(map.coordinates != null && map.coordinates!.isNotEmpty) ? map.coordinates! : 'Coordenadas clasificadas'}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (map.narrativeDescription != null &&
                          map.narrativeDescription!.isNotEmpty) ...[
                        Text(
                          map.narrativeDescription!,
                          style: const TextStyle(
                            color: ValorantTheme.textPrimary,
                            fontSize: 15,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      _InfoLine(
                        label: 'Sitios de Bomba / Sector:',
                        value: (map.tacticalDescription != null &&
                                map.tacticalDescription!.isNotEmpty)
                            ? map.tacticalDescription!
                            : 'Área de operaciones activa',
                      ),
                    ],
                  ),
                ),
                if (map.displayIcon != null && map.displayIcon!.isNotEmpty)
                  _InfoCard(
                    title: 'Plano Táctico (Minimapa)',
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: ValorantTheme.backgroundDark,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 280,
                            maxHeight: 280,
                          ),
                          child: ValorantNetworkImage(
                            url: map.displayIcon,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ======================= DETALLE DE SKIN =======================
  Widget _buildSkinDetail(WeaponSkin skin) {
    final chromasCount = skin.chromas.isNotEmpty ? skin.chromas.length : 1;
    final levelsCount = skin.levels.isNotEmpty ? skin.levels.length : 1;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroHeader(
            imageUrl: skin.wallpaper ?? skin.displayIcon,
            title: skin.displayName,
            fit: BoxFit.contain,
            imagePadding: const EdgeInsets.all(20),
            badge: const _RedBadge(label: 'Aspecto de Arma'),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoCard(
                  title: 'Detalles del Cosmético',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoLine(
                        label: 'Total de Variantes (Cromas):',
                        value: '$chromasCount',
                      ),
                      const SizedBox(height: 6),
                      _InfoLine(
                        label: 'Niveles de animación/remate:',
                        value: '$levelsCount',
                      ),
                    ],
                  ),
                ),
                if (skin.chromas.isNotEmpty) ...[
                  const _SectionTitle(title: 'Variantes de Color (Cromas)'),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: skin.chromas.length,
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 200,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.1,
                    ),
                    itemBuilder: (context, index) {
                      final chroma = skin.chromas[index];
                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ValorantTheme.surfaceDetailCard,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Expanded(
                              child: ValorantNetworkImage(
                                url: chroma.fullRender ?? chroma.displayIcon,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              chroma.displayName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFCBD5E1),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroHeader({
    required String? imageUrl,
    required String title,
    required BoxFit fit,
    EdgeInsets imagePadding = EdgeInsets.zero,
    Widget? badge,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 260,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: ValorantTheme.surfaceDetailCard,
            padding: imagePadding,
            child: ValorantNetworkImage(
              url: imageUrl,
              fit: fit,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 36, 16, 16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Color(0xF20F1923),
                    Color(0x330F1923),
                    Colors.transparent,
                  ],
                  stops: [0.0, 0.75, 1.0],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: ValorantTheme.textPrimary,
                      letterSpacing: 0.6,
                    ),
                  ),
                  if (badge != null) ...[
                    const SizedBox(height: 8),
                    badge,
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const _InfoCard({
    required this.title,
    this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ValorantTheme.surfaceDetailCard,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: ValorantTheme.primaryRed,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: const TextStyle(
                color: Color(0xFF9AA4AF),
                fontSize: 13.5,
              ),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(2, 8, 0, 12),
      padding: const EdgeInsets.only(left: 10),
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: ValorantTheme.primaryRed, width: 3),
        ),
      ),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: ValorantTheme.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _RedBadge extends StatelessWidget {
  final String label;

  const _RedBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: ValorantTheme.primaryRed,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;

  const _InfoLine({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          color: Color(0xFFCBD5E1),
          fontSize: 14.5,
          height: 1.4,
        ),
        children: [
          TextSpan(
            text: '$label ',
            style: const TextStyle(
              color: ValorantTheme.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: value),
        ],
      ),
    );
  }
}
