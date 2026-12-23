import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../data/models/ledger_models.dart';
import '../../l10n/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  String categoryDisplayName(MoneyCategory category) {
    final code = Localizations.localeOf(this).languageCode;
    return code == 'vi' ? category.nameVi : category.nameEn;
  }

  String accountGroupLabel(String group) {
    switch (group) {
      case AccountGroup.cash:
        return l10n.accountsGroupCash;
      case AccountGroup.bank:
        return l10n.accountsGroupBank;
      case AccountGroup.ewallet:
        return l10n.accountsGroupEwallet;
      case AccountGroup.savings:
        return l10n.accountsGroupSavings;
      default:
        return group;
    }
  }
}
