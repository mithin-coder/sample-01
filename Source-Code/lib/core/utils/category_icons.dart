import 'package:material_ui/material_ui.dart';

import '../../data/models/category.dart';

/// Icon used to represent a category throughout the UI.
IconData iconForCategory(Category category) => switch (category) {
      Category.food => Icons.restaurant_outlined,
      Category.medicine => Icons.medication_outlined,
      Category.cosmetic => Icons.spa_outlined,
      Category.other => Icons.category_outlined,
    };
