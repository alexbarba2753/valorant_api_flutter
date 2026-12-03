import 'package:flutter/material.dart';
import '../theme/valorant_theme.dart';

/// Imagen remota con indicador de carga y manejo seguro de errores.
class ValorantNetworkImage extends StatelessWidget {
  final String? url;
  final BoxFit fit;
  final Alignment alignment;
  final double? width;
  final double? height;
  final double fallbackIconSize;

  const ValorantNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.width,
    this.height,
    this.fallbackIconSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = url?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return _buildFallback();
    }

    return Image.network(
      trimmed,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => _buildFallback(),
    );
  }

  Widget _buildFallback() {
    return Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        color: ValorantTheme.textSecondary,
        size: fallbackIconSize,
      ),
    );
  }
}

/// Estado de carga inicial (R5).
class LoadingStateView extends StatelessWidget {
  final String message;

  const LoadingStateView({
    super.key,
    this.message = 'Cargando información...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(strokeWidth: 3.5),
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ValorantTheme.textBody,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Estado de error de conexión o servidor con botón de reintento (R5).
class ErrorStateView extends StatelessWidget {
  final String message;
  final bool isNetworkError;
  final VoidCallback onRetry;
  final String buttonLabel;

  const ErrorStateView({
    super.key,
    required this.message,
    required this.isNetworkError,
    required this.onRetry,
    this.buttonLabel = 'Reintentar conexión',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isNetworkError
                  ? Icons.cloud_off_outlined
                  : Icons.error_outline_rounded,
              size: 56,
              color: ValorantTheme.primaryRed,
            ),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFFF7B85),
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}

/// Estado vacío diferenciado para Favoritos vs. búsqueda/filtros sin resultados (R3, R5, R6).
class EmptyStateView extends StatelessWidget {
  final bool isFavoritesEmpty;
  final String queryLabel;
  final VoidCallback onResetFilters;

  const EmptyStateView({
    super.key,
    required this.isFavoritesEmpty,
    required this.queryLabel,
    required this.onResetFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isFavoritesEmpty ? Icons.star_border_rounded : Icons.search_off_rounded,
              size: 56,
              color: ValorantTheme.textSecondary,
            ),
            const SizedBox(height: 14),
            if (isFavoritesEmpty)
              const Text(
                'Aún no tienes elementos guardados en favoritos.\nToca la estrella (★) en cualquier tarjeta para guardarlo.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: ValorantTheme.textBody,
                  fontSize: 15,
                  height: 1.45,
                ),
              )
            else ...[
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    color: ValorantTheme.textBody,
                    fontSize: 15,
                    height: 1.4,
                  ),
                  children: [
                    const TextSpan(text: 'No se encontraron resultados para '),
                    TextSpan(
                      text: '"$queryLabel"',
                      style: const TextStyle(
                        color: ValorantTheme.primaryRed,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: onResetFilters,
                child: const Text('Restablecer filtros'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
