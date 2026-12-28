import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/core/storage/key_value_store.dart';
import 'package:template_flutter/shared/share/share_service.dart';

void main() {
  test('asks after some good moments and then waits', () async {
    var asked = 0;
    var now = DateTime(2026, 5);
    await withClock(Clock(() => now), () async {
      final prompt = ReviewPrompt(
        MemoryKeyValueStore(),
        show: () async => asked++,
      );
      for (var i = 0; i < ReviewPrompt.momentsNeeded * 3; i++) {
        await prompt.ask();
      }
      expect(asked, 1);
      now = now.add(ReviewPrompt.pause);
      await prompt.ask();
      expect(asked, 2);
    });
  });
}
