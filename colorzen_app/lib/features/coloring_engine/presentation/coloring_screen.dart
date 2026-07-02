import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/coloring_session_state.dart';
import '../domain/loaded_artwork.dart';
import '../domain/vector_region.dart';
import '../providers/coloring_session_provider.dart';
import '../widgets/coloring_canvas_painter.dart';
import '../widgets/palette_bar.dart';

class ColoringScreen extends ConsumerStatefulWidget {
  const ColoringScreen({super.key, required this.assetBasePath});

  final String assetBasePath;

  @override
  ConsumerState<ColoringScreen> createState() => _ColoringScreenState();
}

class _ColoringScreenState extends ConsumerState<ColoringScreen> {
  final _transformationController = TransformationController();
  bool _centered = false;
  double _fitScale = 1.0;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(coloringSessionProvider.notifier).loadArtwork(
            widget.assetBasePath,
          ),
    );
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _fitCanvasIfNeeded(Size viewportSize, LoadedArtwork artwork) {
    if (_centered) return;
    final artworkWidth = artwork.manifest.width.toDouble();
    final artworkHeight = artwork.manifest.height.toDouble();

    final widthScale = viewportSize.width / artworkWidth;
    final heightScale = viewportSize.height / artworkHeight;
    final fitScale = (widthScale < heightScale ? widthScale : heightScale)
        .clamp(0.1, 1.0);

    final dx = (viewportSize.width - artworkWidth * fitScale) / 2;
    final dy = (viewportSize.height - artworkHeight * fitScale) / 2;

    _transformationController.value = Matrix4.translationValues(dx, dy, 0)
      ..scaleByDouble(fitScale, fitScale, 1, 1);
    _fitScale = fitScale;
    _centered = true;
  }

  bool _isFillable(ColoringSessionState session, VectorRegion? region) {
    if (region == null) return false;
    if (session.filledRegionIds.contains(region.regionId)) return false;
    return region.colorId == session.selectedColorId;
  }

  double _distanceToSegment(Offset point, Offset a, Offset b) {
    final ab = b - a;
    final lengthSquared = ab.dx * ab.dx + ab.dy * ab.dy;
    if (lengthSquared == 0) return (point - a).distance;
    final t = (((point - a).dx * ab.dx + (point - a).dy * ab.dy) / lengthSquared)
        .clamp(0.0, 1.0);
    final projection = Offset(a.dx + ab.dx * t, a.dy + ab.dy * t);
    return (point - projection).distance;
  }

  double _distanceToRing(Offset point, List<Offset> ring) {
    if (ring.isEmpty) return double.infinity;
    var minDistance = double.infinity;
    for (var i = 0; i < ring.length; i++) {
      final a = ring[i];
      final b = ring[(i + 1) % ring.length];
      minDistance = math.min(minDistance, _distanceToSegment(point, a, b));
    }
    return minDistance;
  }

  /// Tries the exact tapped point first (via region path hit-testing); if
  /// it doesn't match the selected color, searches for the nearest region
  /// of the right color within a small tolerance (scaled to a roughly
  /// consistent on-screen distance regardless of zoom). Small/thin regions
  /// are easy to miss by a few pixels on a touchscreen, especially once
  /// the artwork is scaled down to fit.
  VectorRegion? _findFillableRegion(
    LoadedArtwork artwork,
    ColoringSessionState session,
    Offset point,
  ) {
    final exact = artwork.regionAt(point);
    if (_isFillable(session, exact)) return exact;

    final toleranceRadius = (12 / _fitScale).clamp(4, 40);
    VectorRegion? best;
    var bestDistance = toleranceRadius;
    for (final region in artwork.regions.values) {
      if (!_isFillable(session, region)) continue;
      for (final polygon in region.polygons) {
        final distance = _distanceToRing(point, polygon.exterior);
        if (distance < bestDistance) {
          bestDistance = distance;
          best = region;
        }
      }
    }
    return best;
  }

  void _handleTapUp(TapUpDetails details) {
    final session = ref.read(coloringSessionProvider);
    final artwork = session.artwork;
    if (artwork == null) return;

    final point = details.localPosition;
    if (point.dx < 0 ||
        point.dy < 0 ||
        point.dx >= artwork.manifest.width ||
        point.dy >= artwork.manifest.height) {
      return;
    }

    if (session.selectedColorId == null) {
      _showMessage('Pick a color from the bar below first');
      return;
    }

    final exactRegion = artwork.regionAt(point);
    if (exactRegion != null &&
        session.filledRegionIds.contains(exactRegion.regionId)) {
      return;
    }

    final fillableRegion = _findFillableRegion(artwork, session, point);
    if (fillableRegion == null) {
      _showMessage('That region is a different color — pick the right one');
      return;
    }

    ref.read(coloringSessionProvider.notifier).fillRegion(fillableRegion.regionId);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 1)));
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(coloringSessionProvider);
    final notifier = ref.read(coloringSessionProvider.notifier);
    final artwork = session.artwork;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coloring'),
        actions: [
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: session.undoStack.isEmpty ? null : notifier.undo,
          ),
          IconButton(
            icon: const Icon(Icons.redo),
            onPressed: session.redoStack.isEmpty ? null : notifier.redo,
          ),
        ],
      ),
      body: artwork == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      WidgetsBinding.instance.addPostFrameCallback(
                        (_) => _fitCanvasIfNeeded(
                          constraints.biggest,
                          artwork,
                        ),
                      );
                      return InteractiveViewer(
                        transformationController: _transformationController,
                        minScale: 0.1,
                        maxScale: 6,
                        child: GestureDetector(
                          onTapUp: _handleTapUp,
                          child: SizedBox(
                            width: artwork.manifest.width.toDouble(),
                            height: artwork.manifest.height.toDouble(),
                            child: CustomPaint(
                              size: Size(
                                artwork.manifest.width.toDouble(),
                                artwork.manifest.height.toDouble(),
                              ),
                              painter: ColoringCanvasPainter(
                                artwork: artwork,
                                filledRegionIds: session.filledRegionIds,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: PaletteBar(
                    artwork: artwork,
                    filledRegionIds: session.filledRegionIds,
                    selectedColorId: session.selectedColorId,
                    onColorSelected: notifier.selectColor,
                  ),
                ),
              ],
            ),
    );
  }
}
