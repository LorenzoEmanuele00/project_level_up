import 'package:flutter_test/flutter_test.dart';
import 'package:levelup/domain/hero_name.dart';

void main() {
  group('cleanHeroName', () {
    test('trims the spaces around the name', () {
      expect(cleanHeroName('  Ada  '), 'Ada');
    });

    test('is null for an empty or blank name', () {
      expect(cleanHeroName(''), isNull);
      expect(cleanHeroName(' \n\t '), isNull);
    });

    test('cuts to the maximum, counting an emoji as one', () {
      final long = '🎮' * (maxHeroNameLength + 5);

      expect(cleanHeroName(long)!.runes.length, maxHeroNameLength);
    });

    test('keeps a name of exactly the maximum', () {
      final name = 'a' * maxHeroNameLength;

      expect(cleanHeroName(name), name);
    });

    test('does not leave a trailing space after the cut', () {
      final name = '${'a' * (maxHeroNameLength - 1)} bcd';

      expect(cleanHeroName(name), 'a' * (maxHeroNameLength - 1));
    });

    test('keeps SQL and accented characters', () {
      expect(cleanHeroName("Robert'); DROP--"), "Robert'); DROP--");
      expect(cleanHeroName('Zoë'), 'Zoë');
    });

    test('strips control characters', () {
      expect(cleanHeroName('A\u0000d\ta\n\u0085'), 'Ada');
    });

    test('strips bidi controls', () {
      const bidi =
          '\u061C\u200E\u200F\u202A\u202B\u202C\u202D\u202E'
          '\u2066\u2067\u2068\u2069';

      expect(cleanHeroName('${bidi}Ada$bidi'), 'Ada');
    });

    test('strips zero width and other invisible characters', () {
      const invisible =
          '\u00AD\u180E\u200B\u200C\u2028\u2029\u2060\u2064\u206F\uFEFF';

      expect(cleanHeroName('A${invisible}da'), 'Ada');
    });

    test('strips them before trimming and before the cut', () {
      expect(cleanHeroName('\u200B Ada \u200B'), 'Ada');
      final long = '\u200B' * 10 + 'a' * maxHeroNameLength;
      expect(cleanHeroName(long), 'a' * maxHeroNameLength);
    });

    test('is null when only invisible characters are left', () {
      expect(cleanHeroName('\u200B\u202E \u200D\u200D'), isNull);
    });

    test('keeps the joiner of an emoji sequence', () {
      const family = '\u{1F468}\u200D\u{1F469}\u200D\u{1F467}';

      expect(cleanHeroName(family), family);
    });
  });
}
