class Ingredient {
  final int id;
  final String name;
  final String usageMetric;
  final int usage;

  Ingredient({
    required this.id,
    required this.name,
    required this.usageMetric,
    required this.usage,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'],
      name: json['name'],
      usageMetric: json['usage_metric'],
      usage: json['usage'],
    );
  }
}

class MenuItem {
  final int id;
  final List<Ingredient> ingredients;
  final bool isAvailable;
  final String name;
  final double price;

  MenuItem({
    required this.id,
    required this.ingredients,
    required this.isAvailable,
    required this.name,
    required this.price,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'],
      ingredients: (json['ingredients'] as List)
          .map((ingredient) => Ingredient.fromJson(ingredient))
          .toList(),
      isAvailable: json['is_available'],
      name: json['name'],
      price: double.parse(json['price']),
    );
  }
}
