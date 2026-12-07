import 'dart:async';

import 'package:flutter/material.dart';

import '../main.dart';
import '../models/soundtrap_models.dart';
import '../widgets/record_photo.dart';
import 'add_record_screen.dart';
import 'ranking_screen.dart';

/// Main map screen with detailed streets, joystick movement, and place pins.
class HomeMapScreen extends StatefulWidget {
  const HomeMapScreen({
    super.key,
    required this.store,
    required this.onOpenArchiveTab,
  });

  final SoundTrapStore store;
  final VoidCallback onOpenArchiveTab;

  @override
  State<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends State<HomeMapScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _quickNoteCtrl = TextEditingController();
  String _query = '';
  PlaceSpot? _manualSelectedPlace;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _quickNoteCtrl.dispose();
    super.dispose();
  }

  void _onJoystickMove(Offset delta) {
    widget.store.moveUser(delta.dx, delta.dy);
    final nearest = widget.store.nearestPlace;
    if (nearest != null) {
      setState(() => _manualSelectedPlace = nearest);
    }
  }

  void _resetToCenter() {
    widget.store.resetUserPosition();
    setState(() => _manualSelectedPlace = widget.store.nearestPlace);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final trimmedQuery = _query.trim().toLowerCase();
        final spots = widget.store.places.where((p) {
          if (trimmedQuery.isEmpty) return true;
          return p.name.toLowerCase().contains(trimmedQuery) ||
              p.address.toLowerCase().contains(trimmedQuery);
        }).toList();

        final currentPlace =
            _manualSelectedPlace ??
            widget.store.nearestPlace ??
            (widget.store.places.isNotEmpty ? widget.store.places.first : null);
        final userPos = widget.store.userPos;

        return SafeArea(
          child: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const SoundTrapBrandLogo(fontSize: 22),
                        const Spacer(),
                        IconButton(
                          onPressed: widget.onOpenArchiveTab,
                          icon: const Icon(
                            Icons.notifications_none_rounded,
                            color: Color(0xFF1E3A8A),
                            size: 25,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (value) {
                          setState(() {
                            _query = value;
                            final trimmed = value.trim();
                            final matches = widget.store.places.where(
                              (p) => p.name.contains(trimmed),
                            );
                            if (trimmed.isNotEmpty && matches.isNotEmpty) {
                              _manualSelectedPlace = matches.first;
                            }
                          });
                        },
                        decoration: const InputDecoration(
                          hintText: '장소를 검색해보세요!',
                          hintStyle: TextStyle(
                            color: Color(0xFF8E99A8),
                            fontSize: 14,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: Color(0xFF8E99A8),
                            size: 21,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        final h = constraints.maxHeight;
                        return InteractiveViewer(
                          minScale: 1.0,
                          maxScale: 2.4,
                          child: SizedBox(
                            width: w,
                            height: h,
                            child: Stack(
                              children: [
                                CustomPaint(
                                  size: Size(w, h),
                                  painter: _DetailedMapPainter(),
                                ),
                                // User location glow
                                Positioned(
                                  left: w * userPos.dx - 54,
                                  top: h * userPos.dy - 54,
                                  child: Container(
                                    width: 108,
                                    height: 108,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          const Color(0xFF3B82F6)
                                              .withValues(alpha: 0.25),
                                          const Color(0xFF3B82F6)
                                              .withValues(alpha: 0.0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: w * userPos.dx - 14,
                                  top: h * userPos.dy - 14,
                                  child: Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFF3B82F6),
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 4,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF2563EB)
                                              .withValues(alpha: 0.35),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                ...spots.map((place) {
                                  final selected = currentPlace?.id == place.id;
                                  final placeRecords = widget.store
                                      .getRecordsByPlace(place.id);
                                  final topRecord = placeRecords.isNotEmpty
                                      ? placeRecords.first
                                      : null;
                                  return Positioned(
                                    left: place.mapX * w - 21,
                                    top: place.mapY * h - 21,
                                    child: GestureDetector(
                                      onTap: () => setState(
                                        () => _manualSelectedPlace = place,
                                      ),
                                      child: Container(
                                        width: 42,
                                        height: 42,
                                        padding: const EdgeInsets.all(2.5),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: selected
                                              ? const Color(0xFF2563EB)
                                              : Colors.white,
                                          boxShadow: [
                                            BoxShadow(
                                              color: const Color(0xFF2563EB)
                                                  .withValues(alpha: 0.30),
                                              blurRadius: 7,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                        ),
                                        child: topRecord != null
                                            ? RecordPhotoView(
                                                record: topRecord,
                                                width: 37,
                                                height: 37,
                                                borderRadius:
                                                    BorderRadius.circular(19),
                                              )
                                            : Container(
                                                decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: Color(0xFF4F8EF7),
                                                ),
                                                child: const Icon(
                                                  Icons.music_note_rounded,
                                                  color: Colors.white,
                                                  size: 18,
                                                ),
                                              ),
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    if (currentPlace != null)
                      Positioned(
                        left: 60,
                        right: 60,
                        top: 24,
                        child: _PlaceFloatingCard(
                          place: currentPlace,
                          store: widget.store,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RankingScreen(
                                  store: widget.store,
                                  initialPlace: currentPlace,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    // Interactive joystick to move user location on the map
                    Positioned(
                      left: 14,
                      bottom: 120,
                      child: _MapJoystick(onMove: _onJoystickMove),
                    ),
                    // Right controls: my location + reset
                    Positioned(
                      right: 14,
                      bottom: 120,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _CircleControl(
                            icon: Icons.near_me_outlined,
                            onTap: _resetToCenter,
                          ),
                          const SizedBox(height: 8),
                          _CircleControl(
                            icon: Icons.my_location_rounded,
                            onTap: () {
                              setState(
                                () => _manualSelectedPlace =
                                    widget.store.nearestPlace,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 14,
                      right: 14,
                      bottom: 12,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 220,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: () async {
                                final created = await Navigator.push<PlaceSpot>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddRecordScreen(
                                      store: widget.store,
                                      initialPlace: currentPlace,
                                      createAtCurrentPosition: true,
                                    ),
                                  ),
                                );
                                if (created != null && mounted) {
                                  setState(
                                    () => _manualSelectedPlace = created,
                                  );
                                }
                              },
                              icon: const Icon(
                                Icons.photo_camera_rounded,
                                size: 20,
                              ),
                              label: const Text(
                                '추가하기',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4B89F5),
                                foregroundColor: Colors.white,
                                elevation: 4,
                                shadowColor: const Color(0xFF2563EB)
                                    .withValues(alpha: 0.35),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFCBD5E1),
                              ),
                            ),
                            child: TextField(
                              controller: _quickNoteCtrl,
                              decoration: InputDecoration(
                                hintText: currentPlace != null
                                    ? '${currentPlace.name} 근처에서 음악 기록 남기기'
                                    : '이곳의 음악을 기록해보세요',
                                hintStyle: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFF94A3B8),
                                ),
                                border: InputBorder.none,
                                isDense: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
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

/// Draggable virtual joystick that moves the user marker across the map.
class _MapJoystick extends StatefulWidget {
  const _MapJoystick({required this.onMove});

  final ValueChanged<Offset> onMove;

  @override
  State<_MapJoystick> createState() => _MapJoystickState();
}

class _MapJoystickState extends State<_MapJoystick> {
  static const double _maxRadius = 22;
  Offset _knobOffset = Offset.zero;
  Timer? _repeatTimer;

  @override
  void dispose() {
    _repeatTimer?.cancel();
    super.dispose();
  }

  void _updateDrag(Offset localDelta) {
    final next = _knobOffset + localDelta;
    final distance = next.distance;
    final clamped = distance > _maxRadius
        ? next * (_maxRadius / distance)
        : next;
    setState(() => _knobOffset = clamped);
    _startRepeatingMove();
  }

  void _startRepeatingMove() {
    _repeatTimer ??= Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (_knobOffset == Offset.zero) return;
      widget.onMove(
        Offset(
          (_knobOffset.dx / _maxRadius) * 0.018,
          (_knobOffset.dy / _maxRadius) * 0.018,
        ),
      );
    });
  }

  void _resetDrag() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
    setState(() => _knobOffset = Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onPanUpdate: (details) => _updateDrag(details.delta),
          onPanEnd: (_) => _resetDrag(),
          onPanCancel: _resetDrag,
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.9),
              border: Border.all(color: const Color(0xFFBFDBFE), width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Center(
              child: Transform.translate(
                offset: _knobOffset,
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF3B82F6),
                  ),
                  child: const Icon(
                    Icons.open_with_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            '이동 조이스틱',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E3A8A),
            ),
          ),
        ),
      ],
    );
  }
}

class _PlaceFloatingCard extends StatelessWidget {
  const _PlaceFloatingCard({
    required this.place,
    required this.store,
    required this.onTap,
  });

  final PlaceSpot place;
  final SoundTrapStore store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final list = store.getRecordsByPlace(place.id);
    final first = list.isNotEmpty ? list.first : null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          elevation: 6,
          shadowColor: Colors.black.withValues(alpha: 0.14),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  if (first != null)
                    RecordPhotoView(
                      record: first,
                      width: 54,
                      height: 54,
                      borderRadius: BorderRadius.circular(12),
                    )
                  else
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.music_note,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          place.name,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Row(
                          children: [
                            Icon(
                              Icons.music_note_rounded,
                              size: 14,
                              color: Color(0xFF2563EB),
                            ),
                            SizedBox(width: 2),
                            Text(
                              '인기 음악 보기',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF374151),
                              ),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 16,
                              color: Color(0xFF374151),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        CustomPaint(size: const Size(16, 8), painter: _CardPointerPainter()),
      ],
    );
  }
}

class _CardPointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CircleControl extends StatelessWidget {
  const _CircleControl({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: const Color(0xFF2563EB), size: 20),
        ),
      ),
    );
  }
}

class _DetailedMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Base map surface
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFF1F4F8),
    );

    // Subtle city blocks
    final blockPaint = Paint()..color = const Color(0xFFE7ECF2);
    final blocks = [
      Rect.fromLTWH(w * 0.05, h * 0.04, w * 0.14, h * 0.08),
      Rect.fromLTWH(w * 0.23, h * 0.05, w * 0.18, h * 0.10),
      Rect.fromLTWH(w * 0.44, h * 0.04, w * 0.14, h * 0.11),
      Rect.fromLTWH(w * 0.06, h * 0.38, w * 0.13, h * 0.12),
      Rect.fromLTWH(w * 0.24, h * 0.36, w * 0.16, h * 0.10),
      Rect.fromLTWH(w * 0.60, h * 0.32, w * 0.14, h * 0.12),
      Rect.fromLTWH(w * 0.78, h * 0.36, w * 0.16, h * 0.11),
      Rect.fromLTWH(w * 0.08, h * 0.74, w * 0.18, h * 0.12),
      Rect.fromLTWH(w * 0.32, h * 0.76, w * 0.16, h * 0.10),
      Rect.fromLTWH(w * 0.64, h * 0.74, w * 0.22, h * 0.12),
    ];
    for (final rect in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        blockPaint,
      );
    }

    // Parks & green areas
    final parkPaint = Paint()..color = const Color(0xFFD5F0DD);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.14, w * 0.30, h * 0.18),
        const Radius.circular(24),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.62, h * 0.06, w * 0.34, h * 0.20),
        const Radius.circular(24),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.38, h * 0.46, w * 0.26, h * 0.11),
        const Radius.circular(18),
      ),
      parkPaint,
    );

    // Hangang River
    final river = Path()
      ..moveTo(0, h * 0.60)
      ..quadraticBezierTo(w * 0.46, h * 0.70, w, h * 0.56);
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFFBAE0FA)
        ..strokeWidth = 48
        ..style = PaintingStyle.stroke,
    );

    // Secondary alleys (fine grid)
    final alleyPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke;
    for (final x in [0.10, 0.18, 0.32, 0.40, 0.58, 0.68, 0.88]) {
      canvas.drawLine(Offset(w * x, 0), Offset(w * x, h), alleyPaint);
    }
    for (final y in [0.10, 0.18, 0.34, 0.43, 0.72, 0.84, 0.92]) {
      canvas.drawLine(Offset(0, h * y), Offset(w, h * y), alleyPaint);
    }

    // Diagonal side streets
    canvas.drawLine(
      Offset(w * 0.04, h * 0.30),
      Offset(w * 0.42, h * 0.12),
      alleyPaint,
    );
    canvas.drawLine(
      Offset(w * 0.56, h * 0.46),
      Offset(w * 0.94, h * 0.28),
      alleyPaint,
    );

    // Major boulevards + bridges across the river
    final roadBorder = Paint()
      ..color = const Color(0xFFD8E0EA)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke;
    final roadFill = Paint()
      ..color = Colors.white
      ..strokeWidth = 7.5
      ..style = PaintingStyle.stroke;

    for (final x in [0.22, 0.49, 0.77]) {
      canvas.drawLine(Offset(w * x, 0), Offset(w * x, h), roadBorder);
      canvas.drawLine(Offset(w * x, 0), Offset(w * x, h), roadFill);
    }
    for (final y in [0.24, 0.50, 0.78]) {
      canvas.drawLine(Offset(0, h * y), Offset(w, h * y), roadBorder);
      canvas.drawLine(Offset(0, h * y), Offset(w, h * y), roadFill);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
