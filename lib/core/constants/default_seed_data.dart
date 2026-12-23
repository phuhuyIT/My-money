import 'package:material_ui/material_ui.dart';

class SeedAccount {
  const SeedAccount({
    required this.id,
    required this.name,
    required this.group,
    required this.iconKey,
    required this.colorValue,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final String group; // cash | bank | ewallet | savings
  final String iconKey;
  final int colorValue;
  final int sortOrder;
}

class SeedCategory {
  const SeedCategory({
    required this.id,
    this.parentId,
    required this.type,
    required this.nameEn,
    required this.nameVi,
    required this.iconKey,
    required this.colorValue,
    required this.sortOrder,
  });

  final String id;
  final String? parentId;
  final String type; // expense | income
  final String nameEn;
  final String nameVi;
  final String iconKey;
  final int colorValue;
  final int sortOrder;
}

class DefaultSeedData {
  DefaultSeedData._();

  static const accounts = <SeedAccount>[
    SeedAccount(
      id: 'acc_cash',
      name: 'Cash',
      group: 'cash',
      iconKey: 'wallet',
      colorValue: 0xFF16A34A,
      sortOrder: 1,
    ),
    SeedAccount(
      id: 'acc_bank',
      name: 'Bank Account',
      group: 'bank',
      iconKey: 'account_balance',
      colorValue: 0xFF0284C7,
      sortOrder: 2,
    ),
    SeedAccount(
      id: 'acc_ewallet',
      name: 'E-Wallet',
      group: 'ewallet',
      iconKey: 'smartphone',
      colorValue: 0xFFDB2777,
      sortOrder: 3,
    ),
    SeedAccount(
      id: 'acc_savings',
      name: 'Savings',
      group: 'savings',
      iconKey: 'savings',
      colorValue: 0xFF7C3AED,
      sortOrder: 4,
    ),
  ];

  static const categories = <SeedCategory>[
    // Expense main categories + subcategories
    SeedCategory(
      id: 'cat_food',
      type: 'expense',
      nameEn: 'Food',
      nameVi: 'Ăn uống',
      iconKey: 'restaurant',
      colorValue: 0xFFEF4444,
      sortOrder: 1,
    ),
    SeedCategory(
      id: 'cat_food_dining',
      parentId: 'cat_food',
      type: 'expense',
      nameEn: 'Eating out',
      nameVi: 'Ăn ngoài',
      iconKey: 'lunch_dining',
      colorValue: 0xFFEF4444,
      sortOrder: 2,
    ),
    SeedCategory(
      id: 'cat_food_groceries',
      parentId: 'cat_food',
      type: 'expense',
      nameEn: 'Groceries',
      nameVi: 'Đi chợ / Siêu thị',
      iconKey: 'shopping_basket',
      colorValue: 0xFFEF4444,
      sortOrder: 3,
    ),
    SeedCategory(
      id: 'cat_food_coffee',
      parentId: 'cat_food',
      type: 'expense',
      nameEn: 'Coffee & Drinks',
      nameVi: 'Cà phê & Đồ uống',
      iconKey: 'local_cafe',
      colorValue: 0xFFEF4444,
      sortOrder: 4,
    ),

    SeedCategory(
      id: 'cat_transport',
      type: 'expense',
      nameEn: 'Transportation',
      nameVi: 'Di chuyển',
      iconKey: 'directions_car',
      colorValue: 0xFF3B82F6,
      sortOrder: 10,
    ),
    SeedCategory(
      id: 'cat_transport_fuel',
      parentId: 'cat_transport',
      type: 'expense',
      nameEn: 'Fuel & Parking',
      nameVi: 'Xăng xe & Gửi xe',
      iconKey: 'local_gas_station',
      colorValue: 0xFF3B82F6,
      sortOrder: 11,
    ),
    SeedCategory(
      id: 'cat_transport_ride',
      parentId: 'cat_transport',
      type: 'expense',
      nameEn: 'Taxi / Grab',
      nameVi: 'Xe công nghệ / Taxi',
      iconKey: 'local_taxi',
      colorValue: 0xFF3B82F6,
      sortOrder: 12,
    ),

    SeedCategory(
      id: 'cat_bills',
      type: 'expense',
      nameEn: 'Bills & Utilities',
      nameVi: 'Hóa đơn & Tiện ích',
      iconKey: 'receipt_long',
      colorValue: 0xFFF59E0B,
      sortOrder: 20,
    ),
    SeedCategory(
      id: 'cat_bills_rent',
      parentId: 'cat_bills',
      type: 'expense',
      nameEn: 'Rent & Housing',
      nameVi: 'Thuê nhà',
      iconKey: 'home',
      colorValue: 0xFFF59E0B,
      sortOrder: 21,
    ),
    SeedCategory(
      id: 'cat_bills_utilities',
      parentId: 'cat_bills',
      type: 'expense',
      nameEn: 'Electric / Water / Net',
      nameVi: 'Điện / Nước / Internet',
      iconKey: 'bolt',
      colorValue: 0xFFF59E0B,
      sortOrder: 22,
    ),

    SeedCategory(
      id: 'cat_shopping',
      type: 'expense',
      nameEn: 'Shopping',
      nameVi: 'Mua sắm',
      iconKey: 'shopping_bag',
      colorValue: 0xFFEC4899,
      sortOrder: 30,
    ),
    SeedCategory(
      id: 'cat_health',
      type: 'expense',
      nameEn: 'Health',
      nameVi: 'Sức khỏe',
      iconKey: 'medical_services',
      colorValue: 0xFF10B981,
      sortOrder: 40,
    ),
    SeedCategory(
      id: 'cat_entertainment',
      type: 'expense',
      nameEn: 'Entertainment',
      nameVi: 'Giải trí',
      iconKey: 'movie',
      colorValue: 0xFF8B5CF6,
      sortOrder: 50,
    ),
    SeedCategory(
      id: 'cat_education',
      type: 'expense',
      nameEn: 'Education',
      nameVi: 'Giáo dục',
      iconKey: 'school',
      colorValue: 0xFF6366F1,
      sortOrder: 60,
    ),
    SeedCategory(
      id: 'cat_other_expense',
      type: 'expense',
      nameEn: 'Other',
      nameVi: 'Chi tiêu khác',
      iconKey: 'category',
      colorValue: 0xFF64748B,
      sortOrder: 90,
    ),

    // Income categories
    SeedCategory(
      id: 'cat_salary',
      type: 'income',
      nameEn: 'Salary',
      nameVi: 'Lương',
      iconKey: 'payments',
      colorValue: 0xFF16A34A,
      sortOrder: 100,
    ),
    SeedCategory(
      id: 'cat_bonus',
      type: 'income',
      nameEn: 'Bonus',
      nameVi: 'Thưởng',
      iconKey: 'card_giftcard',
      colorValue: 0xFF0D9488,
      sortOrder: 110,
    ),
    SeedCategory(
      id: 'cat_allowance',
      type: 'income',
      nameEn: 'Allowance / Gift',
      nameVi: 'Phụ cấp / Quà tặng',
      iconKey: 'redeem',
      colorValue: 0xFF0284C7,
      sortOrder: 120,
    ),
    SeedCategory(
      id: 'cat_other_income',
      type: 'income',
      nameEn: 'Other Income',
      nameVi: 'Thu nhập khác',
      iconKey: 'attach_money',
      colorValue: 0xFF65A30D,
      sortOrder: 190,
    ),
  ];

  static IconData iconForKey(String key) {
    switch (key) {
      case 'wallet':
        return Icons.account_balance_wallet_rounded;
      case 'account_balance':
        return Icons.account_balance_rounded;
      case 'smartphone':
        return Icons.smartphone_rounded;
      case 'savings':
        return Icons.savings_rounded;
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'lunch_dining':
        return Icons.lunch_dining_rounded;
      case 'shopping_basket':
        return Icons.shopping_basket_rounded;
      case 'local_cafe':
        return Icons.local_cafe_rounded;
      case 'directions_car':
        return Icons.directions_car_rounded;
      case 'local_gas_station':
        return Icons.local_gas_station_rounded;
      case 'local_taxi':
        return Icons.local_taxi_rounded;
      case 'receipt_long':
        return Icons.receipt_long_rounded;
      case 'home':
        return Icons.home_rounded;
      case 'bolt':
        return Icons.bolt_rounded;
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'medical_services':
        return Icons.medical_services_rounded;
      case 'movie':
        return Icons.movie_rounded;
      case 'school':
        return Icons.school_rounded;
      case 'payments':
        return Icons.payments_rounded;
      case 'card_giftcard':
        return Icons.card_giftcard_rounded;
      case 'redeem':
        return Icons.redeem_rounded;
      case 'attach_money':
        return Icons.attach_money_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}
