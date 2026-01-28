class Category {
  final int id;
  final String name;
  final int count;

  Category({
    required this.id,
    required this.name,
    required this.count,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      count: json['count'] as int? ?? 0,
    );
  }
}
