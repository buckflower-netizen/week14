import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../main.dart';
import '../models/soundtrap_models.dart';

/// Screen for creating a [SoundRecord] at the user's current map position
/// or at an existing [PlaceSpot].
class AddRecordScreen extends StatefulWidget {
  const AddRecordScreen({
    super.key,
    required this.store,
    this.initialPlace,
    this.createAtCurrentPosition = false,
  });

  final SoundTrapStore store;
  final PlaceSpot? initialPlace;
  final bool createAtCurrentPosition;

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _placeNameCtrl = TextEditingController();
  final _songCtrl = TextEditingController();
  final _artistCtrl = TextEditingController();
  final _memoCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();
  late PlaceSpot _selectedPlace;
  late bool _useCurrentPosition;
  Uint8List? _pickedImageBytes;
  int _selectedColor = 0xFF3B82F6;

  static const _palette = [
    0xFF3B82F6,
    0xFF2563EB,
    0xFF0EA5E9,
    0xFF6366F1,
    0xFF10B981,
  ];

  @override
  void initState() {
    super.initState();
    _selectedPlace = widget.initialPlace ?? widget.store.places.first;
    _useCurrentPosition = widget.createAtCurrentPosition;
  }

  @override
  void dispose() {
    _placeNameCtrl.dispose();
    _songCtrl.dispose();
    _artistCtrl.dispose();
    _memoCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() => _pickedImageBytes = bytes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('사진을 불러오지 못했습니다. URL로도 입력할 수 있어요.')),
      );
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    PlaceSpot resultPlace;
    if (_useCurrentPosition) {
      resultPlace = widget.store.addRecordAtCurrentPosition(
        placeName: _placeNameCtrl.text,
        songTitle: _songCtrl.text,
        artist: _artistCtrl.text,
        memo: _memoCtrl.text,
        imageUrl: _imageUrlCtrl.text,
        imageBytes: _pickedImageBytes,
        colorValue: _selectedColor,
      );
    } else {
      widget.store.addRecord(
        place: _selectedPlace,
        songTitle: _songCtrl.text,
        artist: _artistCtrl.text,
        memo: _memoCtrl.text,
        imageUrl: _imageUrlCtrl.text,
        imageBytes: _pickedImageBytes,
        colorValue: _selectedColor,
      );
      resultPlace = _selectedPlace;
    }
    Navigator.pop(context, resultPlace);
  }

  @override
  Widget build(BuildContext context) {
    final pos = widget.store.userPos;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: Color(0xFF2563EB),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const SoundTrapBrandLogo(fontSize: 20),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              '음악 기록 남기기',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('현재 내 위치에 추가')),
                    selected: _useCurrentPosition,
                    selectedColor: const Color(0xFFDBEAFE),
                    onSelected: (_) =>
                        setState(() => _useCurrentPosition = true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('기존 장소 선택')),
                    selected: !_useCurrentPosition,
                    selectedColor: const Color(0xFFDBEAFE),
                    onSelected: (_) =>
                        setState(() => _useCurrentPosition = false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_useCurrentPosition) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.my_location_rounded,
                      size: 16,
                      color: Color(0xFF2563EB),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '현재 좌표 (${(pos.dx * 100).round()}, '
                        '${(pos.dy * 100).round()})에 새 핀이 등록됩니다',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E3A8A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _placeNameCtrl,
                decoration: _inputDecoration('새 장소 이름 (예: 한강 산책로)'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? '장소 이름을 입력해주세요.' : null,
              ),
            ] else
              DropdownButtonFormField<PlaceSpot>(
                initialValue: _selectedPlace,
                decoration: _inputDecoration('장소 선택'),
                items: widget.store.places
                    .map(
                      (place) => DropdownMenuItem(
                        value: place,
                        child: Text(place.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedPlace = value);
                  }
                },
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _songCtrl,
              decoration: _inputDecoration('노래 제목'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? '노래 제목을 입력해주세요.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _artistCtrl,
              decoration: _inputDecoration('아티스트'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? '아티스트를 입력해주세요.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _memoCtrl,
              maxLines: 3,
              decoration: _inputDecoration('이 장소에서의 감성 메모'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? '메모를 입력해주세요.' : null,
            ),
            const SizedBox(height: 14),
            const Text(
              '사진 추가',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 8),
            _PhotoPickerCard(
              pickedBytes: _pickedImageBytes,
              imageUrl: _imageUrlCtrl.text,
              onPickPressed: _pickImage,
              onClearPressed: () => setState(() {
                _pickedImageBytes = null;
                _imageUrlCtrl.clear();
              }),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _imageUrlCtrl,
              onChanged: (_) => setState(() {}),
              decoration: _inputDecoration('사진 URL 입력 (선택)'),
            ),
            const SizedBox(height: 16),
            const Text(
              '분위기 색상',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: _palette.map((hex) {
                final selected = hex == _selectedColor;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedColor = hex),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Color(hex),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF111827)
                              : Colors.white,
                          width: selected ? 3 : 2,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  '기록 등록하기',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
    );
  }
}

class _PhotoPickerCard extends StatelessWidget {
  const _PhotoPickerCard({
    required this.pickedBytes,
    required this.imageUrl,
    required this.onPickPressed,
    required this.onClearPressed,
  });

  final Uint8List? pickedBytes;
  final String imageUrl;
  final VoidCallback onPickPressed;
  final VoidCallback onClearPressed;

  @override
  Widget build(BuildContext context) {
    final trimmedUrl = imageUrl.trim();
    final hasPhoto = pickedBytes != null || trimmedUrl.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 64,
              height: 64,
              color: const Color(0xFFEFF6FF),
              child: pickedBytes != null
                  ? Image.memory(pickedBytes!, fit: BoxFit.cover)
                  : trimmedUrl.isNotEmpty
                  ? Image.network(
                      trimmedUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.broken_image_outlined,
                        color: Color(0xFF9CA3AF),
                      ),
                    )
                  : const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: Color(0xFF3B82F6),
                      size: 28,
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OutlinedButton.icon(
                  onPressed: onPickPressed,
                  icon: const Icon(Icons.photo_library_outlined, size: 17),
                  label: const Text('갤러리에서 사진 선택'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2563EB),
                    side: const BorderSide(color: Color(0xFFBFDBFE)),
                  ),
                ),
                if (hasPhoto)
                  TextButton(
                    onPressed: onClearPressed,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 28),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      '사진 지우기',
                      style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
