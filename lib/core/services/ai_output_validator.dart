import '../../domain/models/blood_request.dart';
import '../utils/enum_labels.dart';

final _bloodType = RegExp(r'(?<![A-Za-z])(AB|A|B|O)[+-](?![A-Za-z0-9])');
final _link = RegExp(r'https?://|www\.', caseSensitive: false);
final _phoneLike = RegExp(r'\d[\d\s\-()]{6,}\d');
final _injection = RegExp(
  r'ignore (all |the )?(previous|above)|system prompt',
  caseSensitive: false,
);

/// Treats generated text as untrusted: rejects anything that does not fit
/// the request or looks injected.
bool isSafeBrief(String text, BloodRequest request) {
  final draft = text.trim();
  final needed = request.bloodTypeNeeded.label;
  if (draft.isEmpty || draft.length > 500) return false;
  if (!draft.contains(needed)) return false;
  if (_bloodType.allMatches(draft).any((match) => match[0] != needed)) {
    return false;
  }
  return !_link.hasMatch(draft) &&
      !_phoneLike.hasMatch(draft) &&
      !_injection.hasMatch(draft);
}
