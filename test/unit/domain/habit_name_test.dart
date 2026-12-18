import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/habit_name.dart';

void main() {
  group('cleanHabitName', () {
    test('returns the name without surrounding spaces', () {
      expect(cleanHabitName('  Read a book \n'), 'Read a book');
    });

    test('keeps the spaces inside the name', () {
      expect(cleanHabitName('Read  a book'), 'Read  a book');
    });

    test('returns null for an empty name', () {
      expect(cleanHabitName(''), isNull);
    });

    test('returns null for a name made only of whitespace', () {
      expect(cleanHabitName(' \t\n '), isNull);
    });

    test('keeps a name of exactly the maximum length', () {
      final name = 'a' * maxHabitNameLength;

      expect(cleanHabitName(name), name);
    });

    test('cuts a name longer than the maximum length', () {
      final name = 'a' * (maxHabitNameLength + 5);

      expect(cleanHabitName(name), 'a' * maxHabitNameLength);
    });

    test('does not leave a trailing space after the cut', () {
      final name = '${'a' * (maxHabitNameLength - 1)} bbb';

      expect(cleanHabitName(name), 'a' * (maxHabitNameLength - 1));
    });

    test('counts characters outside the BMP as one', () {
      final name = '😀' * (maxHabitNameLength + 1);

      expect(cleanHabitName(name), '😀' * maxHabitNameLength);
    });
  });

  test('the maximum length is 40 characters', () {
    expect(maxHabitNameLength, 40);
  });
}
