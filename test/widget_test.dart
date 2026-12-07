import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:week13_app/main.dart';
import 'package:week13_app/widgets/puppy_avatar.dart';

void main() {
  testWidgets('HomeMapScreen -> RankingScreen -> DetailScreen flow works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('SoundTrap'), findsOneWidget);
    expect(find.text('한강공원'), findsOneWidget);
    expect(find.text('인기 음악 보기'), findsOneWidget);
    expect(find.text('추가하기'), findsOneWidget);
    expect(find.text('이동 조이스틱'), findsOneWidget);

    await tester.tap(find.text('인기 음악 보기'));
    await tester.pumpAndSettle();

    expect(find.text('한강공원 인기 음악 TOP 5'), findsOneWidget);
    expect(find.text('밤편지'), findsOneWidget);
    expect(find.text('아이유 (IU)'), findsOneWidget);
    expect(find.text('★ 이 장소의 대표곡이에요! >'), findsOneWidget);

    await tester.tap(find.text('밤편지'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('이 장소의 다른 기록들'), findsOneWidget);
    expect(find.text('보관함에 추가됨'), findsOneWidget);
    expect(find.text('좋아요'), findsOneWidget);

    // Add a comment and verify the current user's puppy avatar appears
    await tester.enterText(find.byType(TextField).last, '노래 정말 좋아요!');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();
    expect(find.text('천유빈: 노래 정말 좋아요!'), findsOneWidget);
    expect(find.byType(PuppyAvatar), findsOneWidget);
  });

  testWidgets('Bottom navigation switches to ArchiveScreen and MyPageScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.library_music_outlined));
    await tester.pumpAndSettle();
    expect(find.text('내 보관함'), findsOneWidget);
    expect(find.text('밤편지'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('천유빈님.'), findsOneWidget);
    expect(find.text('2022134032@gmail.com'), findsOneWidget);
    expect(find.text('010-2222-3333'), findsOneWidget);
    expect(find.byType(PuppyAvatar), findsOneWidget);
  });

  testWidgets('Ranking tab location badge returns to map tab', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.emoji_events_outlined));
    await tester.pumpAndSettle();
    expect(find.text('한강공원 인기 음악 TOP 5'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.location_on_rounded));
    await tester.pumpAndSettle();
    expect(find.text('이동 조이스틱'), findsOneWidget);
  });

  testWidgets('Adding at current position creates a new pin and record', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('추가하기'));
    await tester.pumpAndSettle();

    expect(find.text('현재 내 위치에 추가'), findsOneWidget);
    expect(find.text('사진 추가'), findsOneWidget);
    expect(find.text('갤러리에서 사진 선택'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), '비밀 산책길');
    await tester.enterText(find.byType(TextFormField).at(1), '좋은 날');
    await tester.enterText(find.byType(TextFormField).at(2), '아이유');
    await tester.enterText(find.byType(TextFormField).at(3), '조이스틱으로 찾은 장소!');

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('기록 등록하기'));
    await tester.pumpAndSettle();

    expect(find.text('비밀 산책길'), findsOneWidget);
  });

  testWidgets('Adding to existing place puts new song at bottom of ranking', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('추가하기'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('기존 장소 선택'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), '맨아래 신곡');
    await tester.enterText(find.byType(TextFormField).at(1), '테스트 가수');
    await tester.enterText(find.byType(TextFormField).at(2), '랭킹 맨밑 테스트');

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('기록 등록하기'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('인기 음악 보기'));
    await tester.pumpAndSettle();

    expect(find.text('6위'), findsOneWidget);
    expect(find.text('맨아래 신곡'), findsOneWidget);
  });
}
