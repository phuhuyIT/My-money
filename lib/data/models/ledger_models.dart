import '../db/app_database.dart';

class TransactionType {
  TransactionType._();

  static const expense = 'expense';
  static const income = 'income';
  static const transfer = 'transfer';
  static const adjustment = 'adjustment';
}

class AccountGroup {
  AccountGroup._();

  static const cash = 'cash';
  static const bank = 'bank';
  static const ewallet = 'ewallet';
  static const savings = 'savings';

  static const ordered = <String>[cash, bank, ewallet, savings];
}

class TransactionSource {
  TransactionSource._();

  static const manual = 'manual';
  static const notification = 'notification';
  static const import = 'import';
}

class AccountWithBalance {
  const AccountWithBalance({
    required this.account,
    required this.balance,
  });

  final Account account;
  final int balance;
}

class CategoryNode {
  const CategoryNode({
    required this.category,
    required this.children,
  });

  final MoneyCategory category;
  final List<MoneyCategory> children;
}

class TransactionWithDetails {
  const TransactionWithDetails({
    required this.transaction,
    required this.account,
    this.toAccount,
    this.category,
    this.parentCategory,
  });

  final LedgerTransaction transaction;
  final Account account;
  final Account? toAccount;
  final MoneyCategory? category;
  final MoneyCategory? parentCategory;
}

class CycleSummary {
  const CycleSummary({
    required this.totalIncome,
    required this.totalExpense,
  });

  final int totalIncome;
  final int totalExpense;

  int get net => totalIncome - totalExpense;
}

class DailyTotal {
  const DailyTotal({
    required this.income,
    required this.expense,
  });

  final int income;
  final int expense;
}

class TransactionFilter {
  const TransactionFilter({
    this.query = '',
    this.type,
    this.accountId,
    this.categoryId,
  });

  final String query;
  final String? type;
  final String? accountId;
  final String? categoryId;

  bool get isEmpty =>
      query.trim().isEmpty &&
      type == null &&
      accountId == null &&
      categoryId == null;

  TransactionFilter copyWith({
    String? query,
    String? Function()? type,
    String? Function()? accountId,
    String? Function()? categoryId,
  }) {
    return TransactionFilter(
      query: query ?? this.query,
      type: type != null ? type() : this.type,
      accountId: accountId != null ? accountId() : this.accountId,
      categoryId: categoryId != null ? categoryId() : this.categoryId,
    );
  }
}
