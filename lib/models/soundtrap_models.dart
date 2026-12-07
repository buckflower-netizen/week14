import 'dart:ui';

import 'package:flutter/foundation.dart';

/// A map location where users can discover and attach music memories.
class PlaceSpot {
  const PlaceSpot({
    required this.id,
    required this.name,
    required this.address,
    required this.mapX,
    required this.mapY,
  });

  final String id;
  final String name;
  final String address;
  final double mapX;
  final double mapY;
}

/// A user comment on a [SoundRecord].
class SoundComment {
  const SoundComment({
    required this.author,
    required this.text,
    this.isCurrentUser = false,
  });

  final String author;
  final String text;
  final bool isCurrentUser;
}

/// A music memory attached to a specific [PlaceSpot].
class SoundRecord {
  SoundRecord({
    required this.id,
    required this.placeId,
    required this.placeName,
    required this.songTitle,
    required this.artist,
    required this.memo,
    required this.author,
    required this.imageUrl,
    required this.colorValue,
    required this.likes,
    this.isLiked = false,
    this.isBookmarked = false,
    required this.durationSeconds,
    this.imageBytes,
    this.previewUrl,
    List<SoundComment>? comments,
  }) : comments = comments ?? [];

  final String id;
  final String placeId;
  final String placeName;
  final String songTitle;
  final String artist;
  final String memo;
  final String author;
  final String imageUrl;
  final Uint8List? imageBytes;
  final int colorValue;
  int likes;
  bool isLiked;
  bool isBookmarked;
  final int durationSeconds;
  String? previewUrl;
  final List<SoundComment> comments;
}

/// In-memory store managing places, user position, sound records, and likes.
class SoundTrapStore extends ChangeNotifier {
  SoundTrapStore({
    required List<PlaceSpot> places,
    required List<SoundRecord> records,
    Offset initialUserPos = const Offset(0.48, 0.44),
  }) : _places = List.of(places),
       _records = List.of(records),
       _userPos = initialUserPos;

  final List<PlaceSpot> _places;
  final List<SoundRecord> _records;
  Offset _userPos;

  /// All registered map places.
  List<PlaceSpot> get places => List.unmodifiable(_places);

  /// All sound records.
  List<SoundRecord> get records => List.unmodifiable(_records);

  /// Normalized user position (`0.0` to `1.0`) on the map.
  Offset get userPos => _userPos;

  /// All records currently saved in the user's archive.
  List<SoundRecord> get bookmarkedRecords =>
      _records.where((r) => r.isBookmarked).toList();

  /// Returns the [PlaceSpot] closest to [userPos], or `null` if empty.
  PlaceSpot? get nearestPlace {
    if (_places.isEmpty) return null;
    PlaceSpot best = _places.first;
    double bestDist = _distanceSquared(best, _userPos);
    for (final place in _places.skip(1)) {
      final dist = _distanceSquared(place, _userPos);
      if (dist < bestDist) {
        bestDist = dist;
        best = place;
      }
    }
    return best;
  }

  double _distanceSquared(PlaceSpot place, Offset pos) {
    final dx = place.mapX - pos.dx;
    final dy = place.mapY - pos.dy;
    return dx * dx + dy * dy;
  }

  /// Moves the user position by normalized deltas `(dx, dy)` within bounds.
  void moveUser(double dx, double dy) {
    _userPos = Offset(
      (_userPos.dx + dx).clamp(0.06, 0.94),
      (_userPos.dy + dy).clamp(0.08, 0.90),
    );
    notifyListeners();
  }

  /// Resets the user position to the default center on the map.
  void resetUserPosition() {
    _userPos = const Offset(0.48, 0.44);
    notifyListeners();
  }

  /// Returns records for [placeId] sorted by likes descending.
  List<SoundRecord> getRecordsByPlace(String placeId) {
    final filtered = _records.where((r) => r.placeId == placeId).toList()
      ..sort((a, b) => b.likes.compareTo(a.likes));
    return filtered;
  }

  /// Toggles the like state of the record matching [recordId].
  void toggleLike(String recordId) {
    final index = _records.indexWhere((r) => r.id == recordId);
    if (index == -1) return;

    final record = _records[index];
    record.isLiked = !record.isLiked;
    record.likes += record.isLiked ? 1 : -1;
    notifyListeners();
  }

  /// Toggles the bookmark state of the record matching [recordId].
  void toggleBookmark(String recordId) {
    final index = _records.indexWhere((r) => r.id == recordId);
    if (index == -1) return;

    _records[index].isBookmarked = !_records[index].isBookmarked;
    notifyListeners();
  }

  /// Appends a new comment by the current user to [recordId].
  void addComment(
    String recordId,
    String text, {
    String author = '천유빈',
    bool isCurrentUser = true,
  }) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final index = _records.indexWhere((r) => r.id == recordId);
    if (index == -1) return;

    _records[index].comments.add(
      SoundComment(author: author, text: trimmed, isCurrentUser: isCurrentUser),
    );
    notifyListeners();
  }

  /// Adds a new [SoundRecord] for [place] at the bottom of its ranking.
  void addRecord({
    required PlaceSpot place,
    required String songTitle,
    required String artist,
    required String memo,
    String author = '천유빈',
    String imageUrl = '',
    Uint8List? imageBytes,
    int colorValue = 0xFF3B82F6,
    int durationSeconds = 210,
  }) {
    final newRecord = SoundRecord(
      id: 'rec_${DateTime.now().microsecondsSinceEpoch}',
      placeId: place.id,
      placeName: place.name,
      songTitle: songTitle.trim(),
      artist: artist.trim(),
      memo: memo.trim(),
      author: author,
      imageUrl: imageUrl.trim(),
      imageBytes: imageBytes,
      colorValue: colorValue,
      likes: 0,
      durationSeconds: durationSeconds,
    );
    _records.add(newRecord);
    notifyListeners();
  }

  /// Creates a new [PlaceSpot] at the current [userPos] and attaches a
  /// [SoundRecord] to it. Returns the newly created [PlaceSpot].
  PlaceSpot addRecordAtCurrentPosition({
    required String placeName,
    required String songTitle,
    required String artist,
    required String memo,
    String author = '천유빈',
    String imageUrl = '',
    Uint8List? imageBytes,
    int colorValue = 0xFF3B82F6,
    int durationSeconds = 210,
  }) {
    final newPlace = PlaceSpot(
      id: 'place_${DateTime.now().microsecondsSinceEpoch}',
      name: placeName.trim(),
      address: '내 현재 위치',
      mapX: _userPos.dx,
      mapY: _userPos.dy,
    );
    _places.add(newPlace);

    addRecord(
      place: newPlace,
      songTitle: songTitle,
      artist: artist,
      memo: memo,
      author: author,
      imageUrl: imageUrl,
      imageBytes: imageBytes,
      colorValue: colorValue,
      durationSeconds: durationSeconds,
    );
    return newPlace;
  }
}
