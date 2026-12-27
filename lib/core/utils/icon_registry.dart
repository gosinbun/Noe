import 'package:material_ui/material_ui.dart';

/// Pemetaan ikon bertipe ketat dari `icon_key` skema DB ke Material Rounded Icons.
final class NoeIconRegistry {
  const NoeIconRegistry._();

  static IconData byKey(String iconKey) {
    return switch (iconKey) {
      'landmark' => Icons.account_balance_rounded,
      'wallet' => Icons.account_balance_wallet_rounded,
      'building-2' => Icons.business_rounded,
      'smartphone' => Icons.smartphone_rounded,
      'shopping-bag' => Icons.shopping_bag_rounded,
      'banknote' => Icons.payments_rounded,
      'utensils' => Icons.restaurant_rounded,
      'car' => Icons.directions_car_rounded,
      'zap' => Icons.bolt_rounded,
      'heart-pulse' => Icons.favorite_rounded,
      'briefcase' => Icons.work_rounded,
      'rotate-ccw' => Icons.replay_rounded,
      'coffee' => Icons.local_cafe_rounded,
      'home' => Icons.home_rounded,
      'gift' => Icons.card_giftcard_rounded,
      'arrow-left-right' => Icons.swap_horiz_rounded,
      _ => Icons.sell_rounded,
    };
  }

  static const List<String> selectableCategoryKeys = <String>[
    'utensils',
    'car',
    'zap',
    'shopping-bag',
    'heart-pulse',
    'coffee',
    'home',
    'gift',
    'briefcase',
    'rotate-ccw',
    'tag',
  ];
}
