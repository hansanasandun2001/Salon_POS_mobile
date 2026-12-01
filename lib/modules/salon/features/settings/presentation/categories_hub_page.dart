import 'package:flutter/material.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/presentation/categories_page.dart';

/// Category Settings (WEB_REFERENCE §3.8.5): tabs Product / Service / Expense.
class CategoriesHubPage extends StatelessWidget {
  const CategoriesHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppHeaderBar(
          title: t.settingsCategories,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        body: Column(
          children: [
            Material(
              color: Colors.white,
              child: TabBar(
                tabs: [
                  Tab(text: t.categoriesProduct),
                  Tab(text: t.categoriesService),
                  Tab(text: t.categoriesExpense),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
