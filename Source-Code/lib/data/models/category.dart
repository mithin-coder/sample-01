/// A product category used for filtering and icons.
enum Category {
  food('Food'),
  medicine('Medicine'),
  cosmetic('Cosmetic'),
  other('Other');

  const Category(this.label);

  /// Human readable name.
  final String label;

  /// Parses a stored category name, falling back to [Category.other].
  static Category fromName(String? name) {
    return Category.values.firstWhere(
      (Category c) => c.name == name,
      orElse: () => Category.other,
    );
  }
}
