typedef Json = Map<String, dynamic>;

Json object(Object? value) {
  if (value is! Map<String, dynamic>) {
    throw const FormatException('Expected JSON object.');
  }
  return value;
}

Json envelope(Object? value) => object(object(value)['data']);

List<T> listOf<T>(Object? value, T Function(Json) parse) {
  if (value is! List) throw const FormatException('Expected JSON list.');
  return List.unmodifiable(value.map((item) => parse(object(item))));
}

int integer(Object? value) {
  if (value is int) return value;
  if (value is String) {
    final parsed = int.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw const FormatException('Expected integer.');
}

num number(Object? value) {
  if (value is num) return value;
  if (value is String) {
    final parsed = num.tryParse(value);
    if (parsed != null && parsed.isFinite) return parsed;
  }
  throw const FormatException('Expected number.');
}

String string(Object? value) {
  if (value is! String) throw const FormatException('Expected string.');
  return value;
}

bool boolean(Object? value) {
  if (value is bool) return value;
  if (value == 0 || value == '0') return false;
  if (value == 1 || value == '1') return true;
  throw const FormatException('Expected boolean.');
}

String? optionalString(Object? value) => value == null ? null : string(value);
int? optionalInt(Object? value) => value == null ? null : integer(value);
DateTime? optionalDate(Object? value) =>
    value == null ? null : DateTime.parse(string(value));

final class Page<T> {
  const Page({
    required this.items,
    required this.current,
    required this.last,
    required this.total,
  });
  final List<T> items;
  final int current;
  final int last;
  final int total;
  bool get hasMore => current < last;

  factory Page.fromJson(Object? value, T Function(Json) parse) {
    final j = object(value);
    return Page(
      items: listOf(j['data'], parse),
      current: integer(j['current_page']),
      last: integer(j['last_page']),
      total: integer(j['total']),
    );
  }
}
