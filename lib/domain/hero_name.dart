/// Most characters a hero name can have: it has to fit the greeting.
const maxHeroNameLength = 24;

/// Characters that show nothing or change how the text around them is laid
/// out: controls, bidi controls, zero width characters and line separators.
/// The zero width joiner (U+200D) stays: emoji sequences are made with it.
final _invisible = RegExp(
  r'[\p{Cc}\u00AD\u061C\u180E\u200B\u200C\u200E\u200F'
  r'\u2028-\u202E\u2060-\u2064\u2066-\u206F\uFEFF]',
  unicode: true,
);

const _joiner = '\u200D';

/// The name to save for what the user typed: without invisible characters and
/// the spaces around it, cut to [maxHeroNameLength] characters (a character
/// outside the BMP, such as an emoji, counts as one).
///
/// Null when nothing is left to see: the name is optional, and the fallback
/// shown instead is localized, so it does not belong here.
String? cleanHeroName(String typed) {
  final trimmed = typed.replaceAll(_invisible, '').trim();
  if (trimmed.replaceAll(_joiner, '').trim().isEmpty) return null;
  final cut = String.fromCharCodes(trimmed.runes.take(maxHeroNameLength));
  return cut.trimRight();
}
