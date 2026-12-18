/// Most characters a habit name can have.
const maxHabitNameLength = 40;

/// The name to save for what the user typed: without the spaces around it
/// and cut to [maxHabitNameLength] characters (a character outside the BMP,
/// such as an emoji, counts as one).
///
/// Null when nothing is left: the caller picks the name to show instead
/// ("Nuova habit"), because that text is localized and does not belong here.
String? cleanHabitName(String typed) {
  final trimmed = typed.trim();
  if (trimmed.isEmpty) return null;
  final cut = String.fromCharCodes(trimmed.runes.take(maxHabitNameLength));
  return cut.trimRight();
}
