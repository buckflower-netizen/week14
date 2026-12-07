import 'package:flutter/material.dart';

import '../main.dart';
import '../models/soundtrap_models.dart';
import '../widgets/record_photo.dart';
import 'detail_screen.dart';

/// Displays bookmarked [SoundRecord] items saved by the user.
class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key, required this.store});

  final SoundTrapStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final saved = store.bookmarkedRecords;

        return SafeArea(
          child: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: const Row(
                  children: [
                    SoundTrapBrandLogo(fontSize: 22),
                    Spacer(),
                    Text(
                      '내 보관함',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: saved.isEmpty
                    ? const Center(
                        child: Text(
                          '보관함에 저장된 음악 기록이 없습니다.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(14),
                        itemCount: saved.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final record = saved[index];
                          return Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(10),
                              leading: RecordPhotoView(
                                record: record,
                                width: 52,
                                height: 52,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              title: Text(
                                record.songTitle,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                              subtitle: Text(
                                '${record.artist} · ${record.placeName}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: IconButton(
                                icon: const Icon(
                                  Icons.bookmark_remove_rounded,
                                  color: Color(0xFF2563EB),
                                ),
                                onPressed: () =>
                                    store.toggleBookmark(record.id),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailScreen(
                                      store: store,
                                      recordId: record.id,
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
