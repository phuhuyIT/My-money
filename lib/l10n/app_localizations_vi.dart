// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'MyMoney';

  @override
  String get navTransactions => 'Giao dịch';

  @override
  String get navStats => 'Thống kê';

  @override
  String get navAccounts => 'Tài khoản';

  @override
  String get navBudgets => 'Ngân sách';
}
