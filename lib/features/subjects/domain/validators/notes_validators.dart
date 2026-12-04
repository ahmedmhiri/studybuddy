/// Pure-Dart validation rules from docs/specs/subjects-notes.md.
/// Each method returns an error message, or `null` when the value is valid.
class NotesValidators {
  const NotesValidators._();

  static const maxContentLength = 20000;

  static String? subjectName(String value) {
    final length = value.trim().length;
    if (length < 1 || length > 40) {
      return 'Name must be 1 to 40 characters';
    }
    return null;
  }

  static String? noteTitle(String value) {
    final length = value.trim().length;
    if (length < 1 || length > 80) {
      return 'Title must be 1 to 80 characters';
    }
    return null;
  }

  static String? noteContent(String value) {
    if (value.length > maxContentLength) {
      return 'Content is limited to $maxContentLength characters';
    }
    return null;
  }
}
