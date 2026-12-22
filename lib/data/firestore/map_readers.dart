/// Small helpers to read typed values out of a Firestore document map.
/// A missing or wrongly typed field throws a [FormatException] with a clear
/// message instead of failing later with a confusing null error.
library;

String readString(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is String) return value;
  throw FormatException('Missing or invalid "$key"');
}

double readDouble(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is num) return value.toDouble();
  throw FormatException('Missing or invalid "$key"');
}

bool readBool(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is bool) return value;
  throw FormatException('Missing or invalid "$key"');
}

DateTime readDate(Map<String, dynamic> map, String key) {
  final value = map[key];
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw FormatException('Missing or invalid "$key"');
}

DateTime? readOptionalDate(Map<String, dynamic> map, String key) {
  if (map[key] == null) return null;
  return readDate(map, key);
}

T readEnum<T extends Enum>(
  Map<String, dynamic> map,
  String key,
  List<T> values,
) {
  final name = readString(map, key);
  for (final value in values) {
    if (value.name == name) return value;
  }
  throw FormatException('Unknown $key: "$name"');
}
