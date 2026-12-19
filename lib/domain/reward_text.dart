/// Most characters a reward name can have.
const maxRewardNameLength = 40;

/// Most characters the optional note of a reward can have.
const maxRewardNoteLength = 80;

/// The name to save for what the user typed: without the spaces around it
/// and cut to [maxRewardNameLength] characters.
///
/// Null when nothing is left: the caller picks the name to show instead
/// ("Nuova reward"), because that text is localized and does not belong here.
String? cleanRewardName(String typed) => _clean(typed, maxRewardNameLength);

/// The note to save for what the user typed, cut to [maxRewardNoteLength]
/// characters. Null when nothing is left: the note is optional.
String? cleanRewardNote(String typed) => _clean(typed, maxRewardNoteLength);

/// [typed] trimmed and cut to [maxRunes] characters (a character outside the
/// BMP, such as an emoji, counts as one); null when it is blank.
String? _clean(String typed, int maxRunes) {
  final trimmed = typed.trim();
  if (trimmed.isEmpty) return null;
  final cut = String.fromCharCodes(trimmed.runes.take(maxRunes));
  return cut.trimRight();
}
