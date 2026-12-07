import 'package:flutter/material.dart';

import '../models/soundtrap_models.dart';

/// Displays a [SoundRecord]'s photo from memory bytes or network URL, with
/// a color-themed fallback.
class RecordPhotoView extends StatelessWidget {
  const RecordPhotoView({
    super.key,
    required this.record,
    required this.width,
    required this.height,
    this.borderRadius = BorderRadius.zero,
  });

  final SoundRecord record;
  final double width;
  final double height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final baseColor = Color(record.colorValue);
    final bytes = record.imageBytes;

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: bytes != null
            ? Image.memory(
                bytes,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    _FallbackArtwork(baseColor: baseColor),
              )
            : record.imageUrl.isEmpty
            ? _FallbackArtwork(baseColor: baseColor)
            : Image.network(
                record.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    _FallbackArtwork(baseColor: baseColor),
              ),
      ),
    );
  }
}

class _FallbackArtwork extends StatelessWidget {
  const _FallbackArtwork({required this.baseColor});

  final Color baseColor;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [baseColor.withValues(alpha: 0.75), baseColor],
        ),
      ),
      child: const Center(
        child: Icon(Icons.music_note_rounded, color: Colors.white, size: 24),
      ),
    );
  }
}
