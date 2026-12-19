import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/reward_text.dart';

void main() {
  group('cleanRewardName', () {
    test('returns the name without surrounding spaces', () {
      expect(cleanRewardName('  Cinema \n'), 'Cinema');
    });

    test('returns null for an empty or blank name', () {
      expect(cleanRewardName(''), isNull);
      expect(cleanRewardName(' \t\n '), isNull);
    });

    test('keeps a name of exactly the maximum length', () {
      final name = 'a' * maxRewardNameLength;
      expect(cleanRewardName(name), name);
    });

    test('cuts a longer name and leaves no trailing space', () {
      final name = '${'a' * (maxRewardNameLength - 1)} bbb';
      expect(cleanRewardName(name), 'a' * (maxRewardNameLength - 1));
    });

    test('counts characters outside the BMP as one', () {
      final name = '🍕' * (maxRewardNameLength + 1);
      expect(cleanRewardName(name), '🍕' * maxRewardNameLength);
    });
  });

  group('cleanRewardNote', () {
    test('returns the note without surrounding spaces', () {
      expect(cleanRewardNote('  Friday night '), 'Friday night');
    });

    test('returns null when nothing is left, the note is optional', () {
      expect(cleanRewardNote(''), isNull);
      expect(cleanRewardNote('   '), isNull);
    });

    test('cuts a note longer than the maximum length', () {
      final note = 'b' * (maxRewardNoteLength + 7);
      expect(cleanRewardNote(note), 'b' * maxRewardNoteLength);
    });

    test('counts characters outside the BMP as one', () {
      final note = '🍕' * (maxRewardNoteLength + 1);
      expect(cleanRewardNote(note), '🍕' * maxRewardNoteLength);
    });
  });

  test('the limits are 40 characters for the name and 80 for the note', () {
    expect(maxRewardNameLength, 40);
    expect(maxRewardNoteLength, 80);
  });
}
