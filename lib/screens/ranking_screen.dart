import 'package:flutter/material.dart';

import '../main.dart';
import '../models/soundtrap_models.dart';
import '../widgets/record_photo.dart';
import 'add_record_screen.dart';
import 'detail_screen.dart';

/// Displays the top 5 popular music records for a selected or nearby place.
class RankingScreen extends StatefulWidget {
  const RankingScreen({
    super.key,
    required this.store,
    this.initialPlace,
    this.showBackButton = true,
    this.followUserLocation = false,
    this.onOpenMapTab,
  });

  final SoundTrapStore store;
  final PlaceSpot? initialPlace;
  final bool showBackButton;
  final bool followUserLocation;
  final VoidCallback? onOpenMapTab;

  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  late PlaceSpot _selectedPlace;

  @override
  void initState() {
    super.initState();
    _selectedPlace = widget.initialPlace ?? widget.store.places.first;
  }

  String _formatLikes(int count) {
    if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return '$count';
  }

  void _openMapFromBadge() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      widget.onOpenMapTab?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final activePlace = widget.followUserLocation
            ? (widget.store.nearestPlace ?? _selectedPlace)
            : _selectedPlace;
        final allForPlace = widget.store.getRecordsByPlace(activePlace.id);
        final topSong = allForPlace.isNotEmpty ? allForPlace.first : null;

        return Scaffold(
          backgroundColor: const Color(0xFFF6F8FB),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: false,
            leading: widget.showBackButton
                ? IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                      color: Color(0xFF2563EB),
                    ),
                    onPressed: () => Navigator.pop(context),
                  )
                : null,
            centerTitle: true,
            title: const SoundTrapBrandLogo(fontSize: 20),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.ios_share_rounded,
                  size: 22,
                  color: Color(0xFF2563EB),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddRecordScreen(
                        store: widget.store,
                        initialPlace: activePlace,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Stack(
                children: [
                  if (topSong != null)
                    RecordPhotoView(
                      record: topSong,
                      width: double.infinity,
                      height: 175,
                    )
                  else
                    Container(
                      width: double.infinity,
                      height: 175,
                      color: const Color(0xFFDBEAFE),
                    ),
                  Positioned(
                    left: 14,
                    top: 12,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(18),
                      elevation: 2,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: _openMapFromBadge,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 15,
                                color: Color(0xFF2563EB),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                activePlace.name,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                transform: Matrix4.translationValues(0, -14, 0),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const _RankBadge(rank: 1, compact: true),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${activePlace.name} 인기 음악 TOP 5',
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ),
                        if (topSong != null)
                          Text(
                            '♥ ${_formatLikes(topSong.likes)}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF374151),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...List.generate(allForPlace.length, (i) {
                      final rec = allForPlace[i];
                      final isFirst = i == 0;
                      return Column(
                        children: [
                          InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailScreen(
                                    store: widget.store,
                                    recordId: rec.id,
                                    placeRecords: allForPlace,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isFirst
                                    ? const Color(0xFFF3F8FF)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                border: isFirst
                                    ? Border.all(color: const Color(0xFFDBEAFE))
                                    : null,
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: 34,
                                        child: _RankBadge(rank: i + 1),
                                      ),
                                      const SizedBox(width: 4),
                                      RecordPhotoView(
                                        record: rec,
                                        width: isFirst ? 56 : 48,
                                        height: isFirst ? 56 : 48,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              rec.songTitle,
                                              style: TextStyle(
                                                fontSize: isFirst ? 15.5 : 14,
                                                fontWeight: FontWeight.w800,
                                                color: const Color(0xFF111827),
                                              ),
                                            ),
                                            Text(
                                              rec.artist,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF6B7280),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () =>
                                            widget.store.toggleLike(rec.id),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.favorite_rounded,
                                              size: 15,
                                              color: Color(0xFFEF4444),
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              _formatLikes(rec.likes),
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF374151),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Color(0xFFDBEAFE),
                                        ),
                                        child: const Icon(
                                          Icons.play_arrow_rounded,
                                          color: Color(0xFF2563EB),
                                          size: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (isFirst) ...[
                                    const SizedBox(height: 8),
                                    const Text(
                                      '★ 이 장소의 대표곡이에요! >',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF2563EB),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          if (i != allForPlace.length - 1 && !isFirst)
                            const Divider(height: 1, color: Color(0xFFE5E7EB)),
                          if (isFirst) const SizedBox(height: 6),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.rank, this.compact = false});

  final int rank;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (rank <= 3) {
      final Color color = switch (rank) {
        1 => const Color(0xFFF59E0B),
        2 => const Color(0xFF94A3B8),
        _ => const Color(0xFFD97706),
      };
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            size: compact ? 20 : 22,
            color: color,
          ),
          if (!compact)
            Text(
              '$rank위',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
        ],
      );
    }

    return Center(
      child: Text(
        '$rank위',
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF6B7280),
        ),
      ),
    );
  }
}
