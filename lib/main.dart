import 'package:flutter/material.dart';

import 'models/soundtrap_models.dart';
import 'screens/archive_screen.dart';
import 'screens/home_map_screen.dart';
import 'screens/my_page_screen.dart';
import 'screens/ranking_screen.dart';
import 'widgets/mobile_frame.dart';

void main() {
  runApp(const MyApp());
}

/// Root application widget for SoundTrap.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final SoundTrapStore _store = _seed();
  int _tabIndex = 0;

  SoundTrapStore _seed() {
    const places = [
      PlaceSpot(
        id: 'hangang',
        name: '한강공원',
        address: '서울 영등포구 여의동로 330',
        mapX: 0.48,
        mapY: 0.44,
      ),
      PlaceSpot(
        id: 'namsan',
        name: '남산타워',
        address: '서울 용산구 남산공원길 105',
        mapX: 0.14,
        mapY: 0.43,
      ),
      PlaceSpot(
        id: 'seongsu',
        name: '성수동 카페거리',
        address: '서울 성동구 연무장길',
        mapX: 0.73,
        mapY: 0.48,
      ),
      PlaceSpot(
        id: 'yeouido',
        name: '여의도 물빛광장',
        address: '서울 영등포구 여의도동 84-4',
        mapX: 0.33,
        mapY: 0.56,
      ),
      PlaceSpot(
        id: 'banpo',
        name: '반포 달빛무지개분수',
        address: '서울 서초구 신반포로11길 40',
        mapX: 0.52,
        mapY: 0.67,
      ),
    ];

    final records = [
      SoundRecord(
        id: 'rec_1',
        placeId: 'hangang',
        placeName: '한강공원',
        songTitle: '밤편지',
        artist: '아이유 (IU)',
        memo: '한강공원에서 들으니 더 좋은 노래예요!\n노을과 함께하는 밤편지 💙',
        author: '노을산책',
        imageUrl: 'https://images.unsplash.com/photo-1517154421773-0529f29ea451?auto=format&fit=crop&w=900&q=80',
        colorValue: 0xFF3B82F6,
        likes: 24700,
        isBookmarked: true,
        durationSeconds: 253,
        comments: [],
      ),
      SoundRecord(
        id: 'rec_2',
        placeId: 'hangang',
        placeName: '한강공원',
        songTitle: '벚꽃 엔딩',
        artist: '버스커버스커',
        memo: '봄바람 불 때 한강에서 빠질 수 없는 곡 🌸',
        author: '여의도산책러',
        imageUrl: 'https://images.unsplash.com/photo-1522383225653-ed111181a951?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFFF472B6,
        likes: 18900,
        durationSeconds: 262,
      ),
      SoundRecord(
        id: 'rec_3',
        placeId: 'hangang',
        placeName: '한강공원',
        songTitle: '서울의 달',
        artist: '아이유',
        memo: '강변 야경 보며 듣는 명곡 🌙',
        author: '야경러버',
        imageUrl: 'https://images.unsplash.com/photo-1538485399081-7191377e8241?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF2563EB,
        likes: 16200,
        durationSeconds: 245,
      ),
      SoundRecord(
        id: 'rec_4',
        placeId: 'hangang',
        placeName: '한강공원',
        songTitle: '여행을 떠나요',
        artist: 'god',
        memo: '주말 피크닉 분위기 UP!',
        author: '피크닉',
        imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF0EA5E9,
        likes: 14800,
        durationSeconds: 215,
      ),
      SoundRecord(
        id: 'rec_5',
        placeId: 'hangang',
        placeName: '한강공원',
        songTitle: '우리의 계절',
        artist: '멜로망스',
        memo: '선선한 저녁 바람과 찰떡이에요.',
        author: '한강러',
        imageUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF6366F1,
        likes: 13900,
        durationSeconds: 230,
      ),
      SoundRecord(
        id: 'rec_6',
        placeId: 'namsan',
        placeName: '남산타워',
        songTitle: '모든 날, 모든 순간',
        artist: '폴킴',
        memo: '케이블카 타고 올라가며 듣기 좋아요.',
        author: '남산뷰',
        imageUrl: 'https://images.unsplash.com/photo-1538485399081-7191377e8241?auto=format&fit=crop&w=900&q=80',
        colorValue: 0xFF3B82F6,
        likes: 15400,
        durationSeconds: 210,
      ),
      SoundRecord(
        id: 'rec_10',
        placeId: 'namsan',
        placeName: '남산타워',
        songTitle: '서울의 잠 못 이루는 밤',
        artist: '10CM',
        memo: '남산 야경 보면서 듣는 감성곡 🌃',
        author: '야경산책',
        imageUrl: 'https://images.unsplash.com/photo-1517154421773-0529f29ea451?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF2563EB,
        likes: 11200,
        durationSeconds: 224,
      ),
      SoundRecord(
        id: 'rec_11',
        placeId: 'namsan',
        placeName: '남산타워',
        songTitle: '비도 오고 그래서',
        artist: '헤이즈',
        memo: '비 오는 날 남산 드라이브 필수곡 ☔',
        author: '드라이버',
        imageUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF6366F1,
        likes: 9400,
        durationSeconds: 206,
      ),
      SoundRecord(
        id: 'rec_12',
        placeId: 'namsan',
        placeName: '남산타워',
        songTitle: '우주를 줄게',
        artist: '볼빨간사춘기',
        memo: '전망대 불빛 아래서 설레는 기분 ✨',
        author: '별빛',
        imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF0EA5E9,
        likes: 7800,
        durationSeconds: 213,
      ),
      SoundRecord(
        id: 'rec_7',
        placeId: 'seongsu',
        placeName: '성수동 카페거리',
        songTitle: 'Square',
        artist: '백예린',
        memo: '성수동 오후 햇살과 어울리는 사운드 ☕',
        author: '성수커피',
        imageUrl: 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?auto=format&fit=crop&w=900&q=80',
        colorValue: 0xFF10B981,
        likes: 14200,
        durationSeconds: 260,
      ),
      SoundRecord(
        id: 'rec_13',
        placeId: 'seongsu',
        placeName: '성수동 카페거리',
        songTitle: '주저하는 연인들을 위해',
        artist: '잔나비',
        memo: '벽돌 골목길 산책하며 듣기 좋아요 🍂',
        author: '성수러',
        imageUrl: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF3B82F6,
        likes: 10800,
        durationSeconds: 265,
      ),
      SoundRecord(
        id: 'rec_14',
        placeId: 'seongsu',
        placeName: '성수동 카페거리',
        songTitle: 'OMG',
        artist: 'NewJeans',
        memo: '팝업스토어 구경하면서 신나게 🎧',
        author: '트렌드',
        imageUrl: 'https://images.unsplash.com/photo-1511920170033-f8396924c348?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF6366F1,
        likes: 8900,
        durationSeconds: 212,
      ),
      SoundRecord(
        id: 'rec_15',
        placeId: 'seongsu',
        placeName: '성수동 카페거리',
        songTitle: 'D (Half Moon)',
        artist: 'DEAN',
        memo: '저녁 무렵 성수 루프탑 분위기 🌙',
        author: '루프탑',
        imageUrl: 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF2563EB,
        likes: 6700,
        durationSeconds: 227,
      ),
      SoundRecord(
        id: 'rec_8',
        placeId: 'yeouido',
        placeName: '여의도 물빛광장',
        songTitle: '한강에서',
        artist: '폴킴',
        memo: '물빛광장 분수 보며 듣기 좋은 노래 🌊',
        author: '여의도러',
        imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=900&q=80',
        colorValue: 0xFF0EA5E9,
        likes: 13100,
        durationSeconds: 225,
      ),
      SoundRecord(
        id: 'rec_16',
        placeId: 'yeouido',
        placeName: '여의도 물빛광장',
        songTitle: '파도',
        artist: 'UN',
        memo: '시원한 물보라랑 너무 잘 어울려요 💙',
        author: '여름날',
        imageUrl: 'https://images.unsplash.com/photo-1517154421773-0529f29ea451?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF3B82F6,
        likes: 9500,
        durationSeconds: 218,
      ),
      SoundRecord(
        id: 'rec_17',
        placeId: 'yeouido',
        placeName: '여의도 물빛광장',
        songTitle: '초록빛',
        artist: '폴킴',
        memo: '잔디밭에 돗자리 깔고 듣는 오후 🌿',
        author: '피크닉러',
        imageUrl: 'https://images.unsplash.com/photo-1522383225653-ed111181a951?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF10B981,
        likes: 7200,
        durationSeconds: 234,
      ),
      SoundRecord(
        id: 'rec_18',
        placeId: 'yeouido',
        placeName: '여의도 물빛광장',
        songTitle: '아로하',
        artist: '조정석',
        memo: '다 같이 따라 부르기 좋은 명곡 🎶',
        author: '여의나루',
        imageUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF6366F1,
        likes: 5800,
        durationSeconds: 245,
      ),
      SoundRecord(
        id: 'rec_9',
        placeId: 'banpo',
        placeName: '반포 달빛무지개분수',
        songTitle: '별 보러 가자',
        artist: '적재',
        memo: '달빛무지개분수 야경과 찰떡이에요 ✨',
        author: '반포산책',
        imageUrl: 'https://images.unsplash.com/photo-1519681393784-d120267933ba?auto=format&fit=crop&w=900&q=80',
        colorValue: 0xFF6366F1,
        likes: 16800,
        durationSeconds: 240,
      ),
      SoundRecord(
        id: 'rec_19',
        placeId: 'banpo',
        placeName: '반포 달빛무지개분수',
        songTitle: '밤이 되니까',
        artist: '펀치',
        memo: '무지개 불빛 켜질 때 딱 듣기 좋아요 🌈',
        author: '달빛',
        imageUrl: 'https://images.unsplash.com/photo-1538485399081-7191377e8241?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF2563EB,
        likes: 12300,
        durationSeconds: 205,
      ),
      SoundRecord(
        id: 'rec_20',
        placeId: 'banpo',
        placeName: '반포 달빛무지개분수',
        songTitle: 'Blueming',
        artist: '아이유 (IU)',
        memo: '분수 쇼 보면서 기분 전환 💙',
        author: '잠수교',
        imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF3B82F6,
        likes: 9100,
        durationSeconds: 217,
      ),
      SoundRecord(
        id: 'rec_21',
        placeId: 'banpo',
        placeName: '반포 달빛무지개분수',
        songTitle: '긴 밤',
        artist: '서리',
        memo: '강바람 맞으며 걷는 반포 밤 산책 🌙',
        author: '새빛섬',
        imageUrl: 'https://images.unsplash.com/photo-1517154421773-0529f29ea451?auto=format&fit=crop&w=600&q=80',
        colorValue: 0xFF0EA5E9,
        likes: 6500,
        durationSeconds: 200,
      ),
    ];

    return SoundTrapStore(places: places, records: records);
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SoundTrap',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3B82F6)),
        useMaterial3: true,
      ),
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        return MobileFrame(child: child);
      },
      home: Scaffold(
        body: IndexedStack(
          index: _tabIndex,
          children: [
            HomeMapScreen(
              store: _store,
              onOpenArchiveTab: () => setState(() => _tabIndex = 2),
            ),
            RankingScreen(
              store: _store,
              showBackButton: false,
              followUserLocation: true,
              onOpenMapTab: () => setState(() => _tabIndex = 0),
            ),
            ArchiveScreen(store: _store),
            MyPageScreen(store: _store),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tabIndex,
          height: 64,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFEAF2FF),
          onDestinationSelected: (index) => setState(() => _tabIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: Color(0xFF2563EB)),
              label: '홈',
            ),
            NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined),
              selectedIcon: Icon(
                Icons.emoji_events_rounded,
                color: Color(0xFF2563EB),
              ),
              label: '주변 랭킹',
            ),
            NavigationDestination(
              icon: Icon(Icons.library_music_outlined),
              selectedIcon: Icon(
                Icons.library_music_rounded,
                color: Color(0xFF2563EB),
              ),
              label: '보관함',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(
                Icons.person_rounded,
                color: Color(0xFF2563EB),
              ),
              label: '마이',
            ),
          ],
        ),
      ),
    );
  }
}

/// Brand wordmark widget displayed in app headers.
class SoundTrapBrandLogo extends StatelessWidget {
  const SoundTrapBrandLogo({super.key, this.fontSize = 22});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: fontSize + 4,
          height: fontSize + 4,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4F8EF7), Color(0xFF2563EB)],
            ),
          ),
          child: Icon(
            Icons.music_note_rounded,
            color: Colors.white,
            size: fontSize * 0.65,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          'SoundTrap',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: const Color(0xFF2563EB),
          ),
        ),
      ],
    );
  }
}
