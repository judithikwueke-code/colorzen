import '../domain/loaded_artwork.dart';

class ColoringSessionState {
  const ColoringSessionState({
    this.artwork,
    this.filledRegionIds = const {},
    this.selectedColorId,
    this.undoStack = const [],
    this.redoStack = const [],
  });

  final LoadedArtwork? artwork;
  final Set<int> filledRegionIds;
  final int? selectedColorId;

  /// Ordered history of filled region IDs, most recent last.
  final List<int> undoStack;
  final List<int> redoStack;

  bool get isComplete =>
      artwork != null && filledRegionIds.length == artwork!.regions.length;

  double get percentComplete => artwork == null || artwork!.regions.isEmpty
      ? 0
      : filledRegionIds.length / artwork!.regions.length;

  ColoringSessionState copyWith({
    LoadedArtwork? artwork,
    Set<int>? filledRegionIds,
    int? selectedColorId,
    bool clearSelectedColor = false,
    List<int>? undoStack,
    List<int>? redoStack,
  }) {
    return ColoringSessionState(
      artwork: artwork ?? this.artwork,
      filledRegionIds: filledRegionIds ?? this.filledRegionIds,
      selectedColorId:
          clearSelectedColor ? null : (selectedColorId ?? this.selectedColorId),
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
    );
  }
}
