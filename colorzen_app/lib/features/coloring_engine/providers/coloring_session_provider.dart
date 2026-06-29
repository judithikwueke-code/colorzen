import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/artwork_loader.dart';
import '../data/progress_repository.dart';
import '../domain/coloring_session_state.dart';
import '../domain/loaded_artwork.dart';

class ColoringSessionNotifier extends Notifier<ColoringSessionState> {
  final _progressRepository = ProgressRepository();
  String? _assetBasePath;

  @override
  ColoringSessionState build() => const ColoringSessionState();

  Future<void> loadArtwork(String assetBasePath) async {
    _assetBasePath = assetBasePath;
    final LoadedArtwork artwork = await ArtworkLoader().load(assetBasePath);
    final savedFilledRegionIds =
        await _progressRepository.loadFilledRegionIds(assetBasePath);
    state = ColoringSessionState(
      artwork: artwork,
      filledRegionIds: savedFilledRegionIds,
    );
  }

  void _persist() {
    final assetBasePath = _assetBasePath;
    if (assetBasePath == null) return;
    _progressRepository.saveFilledRegionIds(
      assetBasePath,
      state.filledRegionIds,
    );
  }

  void selectColor(int colorId) {
    state = state.copyWith(selectedColorId: colorId);
  }

  /// Fills [regionId] if it isn't already filled and its correct color
  /// matches the currently selected palette color.
  void fillRegion(int regionId) {
    final artwork = state.artwork;
    if (artwork == null) return;
    if (state.filledRegionIds.contains(regionId)) return;

    final region = artwork.regions[regionId];
    if (region == null) return;
    if (region.colorId != state.selectedColorId) return;

    state = state.copyWith(
      filledRegionIds: {...state.filledRegionIds, regionId},
      undoStack: [...state.undoStack, regionId],
      redoStack: const [],
    );
    _persist();
  }

  void undo() {
    if (state.undoStack.isEmpty) return;
    final lastRegionId = state.undoStack.last;
    final newFilled = {...state.filledRegionIds}..remove(lastRegionId);
    state = state.copyWith(
      filledRegionIds: newFilled,
      undoStack: state.undoStack.sublist(0, state.undoStack.length - 1),
      redoStack: [...state.redoStack, lastRegionId],
    );
    _persist();
  }

  void redo() {
    if (state.redoStack.isEmpty) return;
    final regionId = state.redoStack.last;
    state = state.copyWith(
      filledRegionIds: {...state.filledRegionIds, regionId},
      undoStack: [...state.undoStack, regionId],
      redoStack: state.redoStack.sublist(0, state.redoStack.length - 1),
    );
    _persist();
  }
}

final coloringSessionProvider =
    NotifierProvider<ColoringSessionNotifier, ColoringSessionState>(
  ColoringSessionNotifier.new,
);
