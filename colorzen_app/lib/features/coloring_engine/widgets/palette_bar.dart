import 'package:flutter/material.dart';

import '../domain/loaded_artwork.dart';

class PaletteBar extends StatelessWidget {
  const PaletteBar({
    super.key,
    required this.artwork,
    required this.filledRegionIds,
    required this.selectedColorId,
    required this.onColorSelected,
  });

  final LoadedArtwork artwork;
  final Set<int> filledRegionIds;
  final int? selectedColorId;
  final ValueChanged<int> onColorSelected;

  bool _isColorComplete(int colorId) {
    final regionsForColor =
        artwork.regions.values.where((r) => r.colorId == colorId);
    return regionsForColor.every((r) => filledRegionIds.contains(r.regionId));
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: artwork.manifest.palette.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final palette = artwork.manifest.palette[index];
          final color =
              Color(int.parse(palette.hex.substring(1), radix: 16) | 0xFF000000);
          final isSelected = selectedColorId == palette.id;
          final isComplete = _isColorComplete(palette.id);

          return GestureDetector(
            onTap: isComplete ? null : () => onColorSelected(palette.id),
            child: Container(
              width: 48,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.black : Colors.black26,
                  width: isSelected ? 3 : 1,
                ),
              ),
              alignment: Alignment.center,
              child: isComplete
                  ? const Icon(Icons.check, color: Colors.white)
                  : Text(
                      '${palette.colorNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
