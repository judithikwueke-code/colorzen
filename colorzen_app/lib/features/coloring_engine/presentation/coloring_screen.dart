import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/loaded_artwork.dart';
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
      ..scale(fitScale);
    _centered = true;
  }

  void _handleTapUp(TapUpDetails details) {
    final session = ref.read(coloringSessionProvider);
    final artwork = session.artwork;
    if (artwork == null) return;

    final x = details.localPosition.dx.floor();
    final y = details.localPosition.dy.floor();
    if (x < 0 ||
        y < 0 ||
        x >= artwork.manifest.width ||
        y >= artwork.manifest.height) {
      return;
    }

    final regionId = artwork.regionIdAt(x, y);
    if (regionId == 0) return;
    if (session.filledRegionIds.contains(regionId)) return;

    final region = artwork.regions[regionId];
    if (region == null) return;

    if (session.selectedColorId == null) {
      _showMessage('Pick a color from the bar below first');
      return;
    }
    if (region.colorId != session.selectedColorId) {
      _showMessage('That region is a different color — pick the right one');
      return;
    }

    ref.read(coloringSessionProvider.notifier).fillRegion(regionId);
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
                            child: FutureBuilder<ui.Image>(
                              future: renderArtworkImage(
                                artwork,
                                session.filledRegionIds,
                              ),
                              builder: (context, snapshot) {
                                if (snapshot.hasError) {
                                  return Center(
                                    child: Text('Render error: ${snapshot.error}'),
                                  );
                                }
                                final image = snapshot.data;
                                if (image == null) {
                                  return const SizedBox.shrink();
                                }
                                return CustomPaint(
                                  size: Size(
                                    artwork.manifest.width.toDouble(),
                                    artwork.manifest.height.toDouble(),
                                  ),
                                  painter: ColoringCanvasPainter(
                                    artwork: artwork,
                                    filledRegionIds: session.filledRegionIds,
                                    image: image,
                                  ),
                                );
                              },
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
