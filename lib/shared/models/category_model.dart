
class Category {
  final String id;
  final String name;

  Category({required this.id, required this.name});

  /// Create a Category from a JSON-like map. This is defensive:
  /// - accepts nulls and different id/name keys
  /// - converts non-string ids to String
  factory Category.fromJson(dynamic json) {
    if (json == null) {
      return Category(id: '', name: '');
    }

    Map<String, dynamic> map;
    if (json is Map<String, dynamic>) {
      map = json;
    } else if (json is Map) {
      map = Map<String, dynamic>.from(json);
    } else {
      // Unknown shape, return empty
      return Category(id: '', name: json.toString());
    }

    final idValue = map['_id'] ?? map['id'] ?? map['ID'] ?? '';
    final nameValue = map['name'] ?? map['title'] ?? map['label'] ?? '';

    return Category(
      id: idValue?.toString() ?? '',
      name: nameValue?.toString() ?? '',
    );
  }
}
