import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/widgets/app_header_bar.dart';

/// A settings detail page with web-style tabs (General, Staff, Categories)
/// and a back arrow ("Back to all settings").
class SettingsTabsPage extends StatelessWidget {
  const SettingsTabsPage({
    super.key,
    required this.title,
    required this.tabs,
    required this.children,
    this.bottom,
  });

  final String title;
  final List<String> tabs;
  final List<Widget> children;

  /// Optional sticky bar under the tabs (e.g. Save / Reset).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppHeaderBar(
          title: title,
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        bottomNavigationBar: bottom,
        body: Column(
          children: [
            Material(
              color: AppColors.surface,
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: AppColors.rose,
                unselectedLabelColor: AppColors.inkMuted,
                indicatorColor: AppColors.rose,
                tabs: [for (final t in tabs) Tab(text: t)],
              ),
            ),
            Expanded(child: TabBarView(children: children)),
          ],
        ),
      ),
    );
  }
}
