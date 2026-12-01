import 'package:flutter/material.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/presentation/categories_page.dart';
import 'package:pos/modules/salon/features/settings/presentation/widgets/settings_tabs_page.dart';

/// Category Settings (WEB_REFERENCE §3.8.5): tabs Product / Service / Expense.
class CategoriesHubPage extends StatelessWidget {
  const CategoriesHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SettingsTabsPage(
      title: t.settingsCategories,
      tabs: [t.catTabProduct, t.catTabService, t.catTabExpense],
      children: [
        CategoriesPage(
          embedded: true,
          path: 'products/categories',
          title: t.categoriesProduct,
        ),
        CategoriesPage(
          embedded: true,
          path: 'services/categories',
          title: t.categoriesService,
        ),
        CategoriesPage(
          embedded: true,
          path: 'ledger/expenses/categories',
          title: t.categoriesExpense,
        ),
      ],
    );
  }
}
