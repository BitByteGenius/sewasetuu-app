import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/festival_theme_config.dart';

/// Large, seamlessly edge-blended cultural hero illustration with a soft
/// radiant light aura behind it (zero circular sticker vignette look).
///
/// Priority order:
/// 1. Live remote `artworkUrl` via [CachedNetworkImage] (API / CDN override).
/// 2. Bundled high-craft illustration asset (`heroArtworkAsset` in `assets/festivals/`).
/// 3. Minimal celebratory badge fallback for `Default` or pending CDN assets.
class FestivalHeroArtwork extends StatelessWidget {
  final FestivalThemeConfig theme;
  final double size;

  const FestivalHeroArtwork({
    super.key,
    required this.theme,
    this.size = 142,
  });

  @override
  Widget build(BuildContext context) {
    final Widget artwork;
    if (theme.artworkUrl != null && theme.artworkUrl!.isNotEmpty) {
      artwork = CachedNetworkImage(
        imageUrl: theme.artworkUrl!,
        width: size,
        height: size,
        fit: BoxFit.contain,
        fadeInDuration: const Duration(milliseconds: 220),
        placeholder: (_, __) => _buildLocalOrFallback(),
        errorWidget: (_, __, ___) => _buildLocalOrFallback(),
      );
    } else {
      artwork = _buildLocalOrFallback();
    }

    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Soft radiant light aura blending artwork into hero backdrop
            Container(
              width: size * 1.15,
              height: size * 1.15,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    theme.glowColor.withValues(alpha: 0.28),
                    theme.glowColor.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
            artwork,
          ],
        ),
      ),
    );
  }

  Widget _buildLocalOrFallback() {
    final assetPath = theme.heroArtworkAsset;
    if (assetPath != null && assetPath.isNotEmpty) {
      // Wide feathered edge mask so edges dissolve completely into the hero gradient
      return ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => const RadialGradient(
          center: Alignment.center,
          radius: 0.56,
          colors: [
            Colors.white,
            Colors.white,
            Colors.transparent,
          ],
          stops: [0.0, 0.58, 1.0],
        ).createShader(bounds),
        child: Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
          cacheWidth: 512,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => _buildMinimalEmblem(),
        ),
      );
    }
    return _buildMinimalEmblem();
  }

  Widget _buildMinimalEmblem() {
    final iconData = switch (theme.id) {
      FestivalThemeIds.newYear => Icons.celebration_rounded,
      FestivalThemeIds.holi => Icons.palette_rounded,
      FestivalThemeIds.janmashtami => Icons.auto_awesome_rounded,
      FestivalThemeIds.rakshaBandhan => Icons.favorite_rounded,
      FestivalThemeIds.dussehra => Icons.local_fire_department_rounded,
      FestivalThemeIds.independenceDay => Icons.flag_rounded,
      _ => Icons.home_rounded,
    };

    return Center(
      child: Container(
        width: size * 0.58,
        height: size * 0.58,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.24),
              Colors.white.withValues(alpha: 0.06),
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.22),
            width: 1.2,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              iconData,
              size: size * 0.26,
              color: Colors.white.withValues(alpha: 0.94),
            ),
            if (theme.id == FestivalThemeIds.newYear)
              Positioned(
                bottom: size * 0.09,
                child: const Text(
                  '2027',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: Color(0xFFFDE68A),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
