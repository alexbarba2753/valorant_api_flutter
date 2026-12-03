import 'dart:async';
import 'package:flutter/material.dart';
import '../models/valorant_models.dart';
import '../services/favorites_service.dart';
import '../services/valorant_service.dart';
import '../theme/valorant_theme.dart';
import '../widgets/state_views.dart';
import '../widgets/valorant_card.dart';
import 'valorant_detail_screen.dart';

/// Pantalla principal del catálogo multi-categoría de Valorant (R1, R2, R3, R5, R6).
class ValorantListScreen extends StatefulWidget {
  final ValorantService? valorantService;
  final FavoritesService? favoritesService;

  const ValorantListScreen({
    super.key,
    this.valorantService,
    this.favoritesService,
  });

  @override
  State<ValorantListScreen> createState() => _ValorantListScreenState();
}

class _ValorantListScreenState extends State<ValorantListScreen> {
  late final ValorantService _valorantService;
  late final FavoritesService _favoritesService;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;

  // Categoría activa (R1 y R6)
  ValorantCategory _selectedCategory = ValorantCategory.agents;

  // Búsqueda y filtros rápidos (R3)
  String _searchTerm = '';
  String _selectedFilter = 'Todos';
  List<String> _availableFilters = [];

  // Colecciones de datos
  List<Object> _allItems = [];
  List<Object> _filteredItems = [];
  List<Object> _displayedItems = [];

  // Paginación local / Infinite Scroll (R2) y Estados (R5)
  static const int _pageSize = 6;
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  bool _isNetworkError = false;

  @override
  void initState() {
    super.initState();
    _valorantService = widget.valorantService ?? ValorantService();
    _favoritesService = widget.favoritesService ?? FavoritesService.instance;
    _scrollController.addListener(_onScroll);
    _initialize();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    await _favoritesService.refreshCache();
    await _loadCategoryData();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= maxScroll - 250) {
      _loadMore();
    }
  }

  /// Carga los datos de la categoría activa desde la API o almacenamiento local (R5, R6, R7).
  Future<void> _loadCategoryData({bool isRefresh = false}) async {
    if (!mounted) return;
    setState(() {
      if (!isRefresh) {
        _isLoading = true;
      }
      _errorMessage = null;
      _isNetworkError = false;
      if (!isRefresh) {
        _allItems = [];
        _filteredItems = [];
        _displayedItems = [];
      }
      _currentPage = 1;
      _hasMore = true;
    });

    try {
      await _favoritesService.refreshCache();
      List<Object> data;

      switch (_selectedCategory) {
        case ValorantCategory.agents:
          data = await _valorantService.getAgents();
          break;
        case ValorantCategory.maps:
          data = await _valorantService.getMaps();
          break;
        case ValorantCategory.skins:
          data = await _valorantService.getSkins(forceRefresh: isRefresh);
          break;
        case ValorantCategory.favorites:
          data = await _favoritesService.getFavorites();
          break;
      }

      if (!mounted) return;
      setState(() {
        _allItems = data;
        _updateAvailableFilters();
        _applyFilterInternal();
        _isLoading = false;
      });
    } on ValorantApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isNetworkError = e.isNetworkError;
        _isLoading = false;
        _hasMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _selectedCategory == ValorantCategory.favorites
            ? 'No se pudieron recuperar los favoritos locales.'
            : 'Ocurrió un error al cargar la información. Intenta de nuevo.';
        _isNetworkError = false;
        _isLoading = false;
        _hasMore = false;
      });
    }
  }

  /// Genera dinámicamente los chips de filtro según la categoría activa (R3).
  void _updateAvailableFilters() {
    switch (_selectedCategory) {
      case ValorantCategory.agents:
        final roles = _allItems
            .whereType<Agent>()
            .map((a) => a.role?.displayName)
            .whereType<String>()
            .where((r) => r.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
        _availableFilters = ['Todos', ...roles];
        _selectedFilter = 'Todos';
        break;

      case ValorantCategory.maps:
        final sectors = _allItems
            .whereType<ValorantMap>()
            .map((m) => m.tacticalDescription)
            .whereType<String>()
            .where((s) => s.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
        _availableFilters = ['Todos', ...sectors];
        _selectedFilter = 'Todos';
        break;

      case ValorantCategory.skins:
        _availableFilters = const [
          'Todas',
          'Vandal',
          'Phantom',
          'Operator',
          'Sheriff',
          'Ghost',
          'Spectre',
          'Cuchillo',
        ];
        _selectedFilter = 'Todas';
        break;

      case ValorantCategory.favorites:
        _availableFilters = const ['Todos', 'Agentes', 'Mapas', 'Skins'];
        _selectedFilter = 'Todos';
        break;
    }
  }

  /// Aplica filtro de chip + término de búsqueda y reinicia paginación a la página 1 (R3).
  void _applyFilterInternal() {
    final query = _searchTerm.trim().toLowerCase();
    final filter = _selectedFilter;

    _filteredItems = _allItems.where((item) {
      if (!_matchesChipFilter(item, filter)) {
        return false;
      }
      if (query.isEmpty) {
        return true;
      }
      return _matchesSearchQuery(item, query);
    }).toList();

    _currentPage = 1;
    _displayedItems = [];
    _hasMore = true;
    _appendNextBatchInternal();
  }

  bool _matchesChipFilter(Object item, String filter) {
    switch (_selectedCategory) {
      case ValorantCategory.agents:
        if (filter == 'Todos') return true;
        return item is Agent && item.role?.displayName == filter;

      case ValorantCategory.maps:
        if (filter == 'Todos') return true;
        return item is ValorantMap && item.tacticalDescription == filter;

      case ValorantCategory.skins:
        if (filter == 'Todas') return true;
        if (item is! WeaponSkin) return false;
        final lowerName = item.displayName.toLowerCase();
        if (filter == 'Cuchillo') {
          return lowerName.contains('cuchillo') ||
              lowerName.contains('knife') ||
              lowerName.contains('navaja') ||
              lowerName.contains('espada') ||
              lowerName.contains('daga') ||
              lowerName.contains('karambit') ||
              lowerName.contains('katana') ||
              lowerName.contains('hacha') ||
              lowerName.contains('cuerpo a cuerpo');
        }
        return lowerName.contains(filter.toLowerCase());

      case ValorantCategory.favorites:
        if (filter == 'Todos') return true;
        if (item is! FavoriteItem) return false;
        if (filter == 'Agentes') return item.category == 'agents';
        if (filter == 'Mapas') return item.category == 'maps';
        if (filter == 'Skins') return item.category == 'skins';
        return true;
    }
  }

  bool _matchesSearchQuery(Object item, String query) {
    if (item is Agent) {
      final name = item.displayName.toLowerCase();
      final role = (item.role?.displayName ?? '').toLowerCase();
      final desc = item.description.toLowerCase();
      return name.contains(query) || role.contains(query) || desc.contains(query);
    }
    if (item is ValorantMap) {
      final name = item.displayName.toLowerCase();
      final sector = (item.tacticalDescription ?? '').toLowerCase();
      final coords = (item.coordinates ?? '').toLowerCase();
      return name.contains(query) ||
          sector.contains(query) ||
          coords.contains(query);
    }
    if (item is WeaponSkin) {
      return item.displayName.toLowerCase().contains(query);
    }
    if (item is FavoriteItem) {
      final name = item.displayName.toLowerCase();
      final sub = (item.subtitle ?? '').toLowerCase();
      final extra = (item.extraInfo ?? '').toLowerCase();
      return name.contains(query) || sub.contains(query) || extra.contains(query);
    }
    return false;
  }

  /// Anexa el siguiente lote de 6 elementos sin duplicados (R2).
  void _appendNextBatchInternal() {
    final startIndex = (_currentPage - 1) * _pageSize;
    if (startIndex >= _filteredItems.length) {
      _hasMore = false;
      return;
    }
    final endIndex = (startIndex + _pageSize).clamp(0, _filteredItems.length);
    final batch = _filteredItems.sublist(startIndex, endIndex);
    _displayedItems = [..._displayedItems, ...batch];
    if (_displayedItems.length >= _filteredItems.length) {
      _hasMore = false;
    }
  }

  /// Carga incremental protegida contra solicitudes simultáneas y fallos (R2 y R5).
  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore || _isLoading) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      await Future<void>.delayed(const Duration(milliseconds: 350));
      if (!mounted) return;
      setState(() {
        _currentPage++;
        _appendNextBatchInternal();
      });
    } catch (_) {
      if (mounted) {
        _showSnackBar('No se pudieron cargar más elementos.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  void _onCategorySelected(ValorantCategory category) {
    if (category == _selectedCategory) return;
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _selectedCategory = category;
      _searchTerm = '';
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
    _loadCategoryData();
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() {
        _searchTerm = value;
        _applyFilterInternal();
      });
    });
  }

  void _onClearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _searchTerm = '';
      _selectedFilter =
          _availableFilters.isNotEmpty ? _availableFilters.first : 'Todos';
      _applyFilterInternal();
    });
  }

  void _onSelectFilter(String option) {
    if (option == _selectedFilter) return;
    setState(() {
      _selectedFilter = option;
      _applyFilterInternal();
    });
  }

  String _extractUuid(Object item) {
    if (item is Agent) return item.uuid;
    if (item is ValorantMap) return item.uuid;
    if (item is WeaponSkin) return item.uuid;
    if (item is FavoriteItem) return item.uuid;
    return '';
  }

  FavoriteItem _toFavoriteItem(Object item) {
    if (item is FavoriteItem) return item;
    if (item is Agent) {
      return FavoriteItem(
        uuid: item.uuid,
        category: 'agents',
        displayName: item.displayName,
        subtitle: item.role?.displayName ?? 'Agente',
        imageUrl: item.fullPortrait ?? item.displayIcon ?? '',
        extraInfo: item.description,
      );
    }
    if (item is ValorantMap) {
      return FavoriteItem(
        uuid: item.uuid,
        category: 'maps',
        displayName: item.displayName,
        subtitle: item.tacticalDescription ?? item.coordinates ?? 'Mapa',
        imageUrl: item.splash ?? item.displayIcon ?? '',
        extraInfo: item.narrativeDescription ?? '',
      );
    }
    final skin = item as WeaponSkin;
    return FavoriteItem(
      uuid: skin.uuid,
      category: 'skins',
      displayName: skin.displayName,
      subtitle: 'Aspecto de Arma',
      imageUrl: skin.displayIcon ?? skin.wallpaper ?? '',
      extraInfo: '',
    );
  }

  Future<void> _toggleFavorite(Object item) async {
    final favItem = _toFavoriteItem(item);
    final isAdded = await _favoritesService.toggleFavorite(favItem);
    if (!mounted) return;

    if (_selectedCategory == ValorantCategory.favorites) {
      await _loadCategoryData(isRefresh: true);
    } else {
      setState(() {});
    }

    _showSnackBar(
      isAdded ? '★ Agregado a favoritos' : '☆ Eliminado de favoritos',
    );
  }

  Future<void> _goToDetail(Object item) async {
    final uuid = _extractUuid(item);
    if (uuid.isEmpty) return;

    final String detailCategory = _selectedCategory == ValorantCategory.favorites
        ? (item is FavoriteItem ? item.category : 'agents')
        : _selectedCategory.apiKey;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ValorantDetailScreen(
          category: detailCategory,
          id: uuid,
          valorantService: _valorantService,
          favoritesService: _favoritesService,
        ),
      ),
    );

    if (!mounted) return;
    await _favoritesService.refreshCache();
    if (_selectedCategory == ValorantCategory.favorites) {
      await _loadCategoryData(isRefresh: true);
    } else {
      setState(() {});
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 2200),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Valorant Explorer'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _isLoading ? null : () => _loadCategoryData(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildCategorySelector(),
          _buildSearchBar(),
          if (_availableFilters.length > 1) _buildFilterChips(),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Container(
      color: ValorantTheme.backgroundDark,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
      child: Container(
        decoration: BoxDecoration(
          color: ValorantTheme.surfaceCard,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(3),
        child: Row(
          children: ValorantCategory.values.map((category) {
            final isSelected = category == _selectedCategory;
            return Expanded(
              child: GestureDetector(
                onTap: () => _onCategorySelected(category),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? ValorantTheme.primaryRed
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    category.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFFA3AFBD),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: ValorantTheme.backgroundDark,
      padding: const EdgeInsets.fromLTRB(10, 4, 10, 6),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        style: const TextStyle(color: Colors.white, fontSize: 14.5),
        decoration: InputDecoration(
          hintText: 'Buscar por nombre o rol...',
          hintStyle: const TextStyle(
            color: ValorantTheme.textSecondary,
            fontSize: 14.5,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: ValorantTheme.primaryRed,
            size: 20,
          ),
          suffixIcon: _searchController.text.isNotEmpty || _searchTerm.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close,
                    color: ValorantTheme.primaryRed,
                    size: 19,
                  ),
                  onPressed: _onClearSearch,
                )
              : null,
          filled: true,
          fillColor: ValorantTheme.surfaceCard,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      decoration: const BoxDecoration(
        color: ValorantTheme.backgroundDark,
        border: Border(
          bottom: BorderSide(color: Color(0x40FF4655), width: 1),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
      child: Row(
        children: [
          const Text(
            'FILTRAR:',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: ValorantTheme.primaryRed,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _availableFilters.map((option) {
                  final isActive = option == _selectedFilter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(option),
                      selected: isActive,
                      onSelected: (_) => _onSelectFilter(option),
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      backgroundColor: ValorantTheme.surfaceDetailCard,
                      selectedColor: ValorantTheme.primaryRed,
                      labelStyle: TextStyle(
                        color: isActive ? Colors.white : ValorantTheme.textBody,
                        fontSize: 12.5,
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.w400,
                      ),
                      side: BorderSide(
                        color: isActive
                            ? ValorantTheme.primaryRed
                            : const Color(0x14FFFFFF),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingStateView();
    }

    if (_errorMessage != null) {
      return RefreshIndicator(
        onRefresh: () => _loadCategoryData(isRefresh: true),
        child: ErrorStateView(
          message: _errorMessage!,
          isNetworkError: _isNetworkError,
          onRetry: () => _loadCategoryData(),
        ),
      );
    }

    if (_displayedItems.isEmpty) {
      final isFavoritesEmpty =
          _selectedCategory == ValorantCategory.favorites &&
              _searchTerm.trim().isEmpty &&
              _selectedFilter == 'Todos';
      return RefreshIndicator(
        onRefresh: () => _loadCategoryData(isRefresh: true),
        child: EmptyStateView(
          isFavoritesEmpty: isFavoritesEmpty,
          queryLabel:
              _searchTerm.trim().isNotEmpty ? _searchTerm.trim() : _selectedFilter,
          onResetFilters: _onClearSearch,
        ),
      );
    }

    return RefreshIndicator(
      color: ValorantTheme.primaryRed,
      backgroundColor: ValorantTheme.surfaceCard,
      onRefresh: () => _loadCategoryData(isRefresh: true),
      child: ListView.builder(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 6, bottom: 24),
        itemCount: _displayedItems.length + 1,
        itemBuilder: (context, index) {
          if (index == _displayedItems.length) {
            return _buildListFooter();
          }

          final item = _displayedItems[index];
          final uuid = _extractUuid(item);
          return ValorantCard(
            item: item,
            category: _selectedCategory,
            isFavorite: _favoritesService.isFavorite(uuid),
            onTap: () => _goToDetail(item),
            onToggleFavorite: () => _toggleFavorite(item),
          );
        },
      ),
    );
  }

  Widget _buildListFooter() {
    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            SizedBox(width: 12),
            Text(
              'Cargando más elementos...',
              style: TextStyle(
                color: ValorantTheme.textSecondary,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      );
    }

    if (_hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Center(
          child: TextButton.icon(
            onPressed: _loadMore,
            icon: const Icon(Icons.expand_more, color: ValorantTheme.primaryRed),
            label: const Text(
              'Cargar más elementos',
              style: TextStyle(color: ValorantTheme.primaryRed),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
      child: Text(
        'Fin del catálogo • ${_displayedItems.length} elementos cargados',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: ValorantTheme.textSecondary,
          fontSize: 13.5,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
