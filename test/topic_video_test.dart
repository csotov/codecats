import 'dart:io';

import 'package:codecats/data/topic_videos.dart';
import 'package:codecats/data/worlds.dart';
import 'package:codecats/services/progress.dart';
import 'package:codecats/ui/topic_video.dart';
import 'package:codecats/ui/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('every topic video exists and introduces a real level', () {
    for (final e in kTopicVideos.entries) {
      expect(File(e.value.asset).existsSync(), isTrue, reason: e.value.asset);
      expect(levelById(e.key), isNotNull, reason: e.key);
      expect(levelById(e.key)!.concepts, isNotEmpty);
      expect(e.value.seconds, greaterThan(10));
    }
  });

  testWidgets('the topic video offer shows once', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await Progress.instance.ensureLoaded();
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.theme,
        home: Builder(
            builder: (c) => FilledButton(
                key: const ValueKey('open'),
                onPressed: () => maybeShowTopicVideo(c, 'w5l6'),
                child: const Text('x')))));
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pump();
    expect(find.byKey(const ValueKey('tv-play')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tv-skip')));
    await tester.pump();
    expect(find.byKey(const ValueKey('tv-play')), findsNothing);
    expect(Progress.instance.talkSeen('tv_v2_w5l6'), isTrue);
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pump();
    expect(find.byKey(const ValueKey('tv-play')), findsNothing);
    tester.takeException();
  });
}
