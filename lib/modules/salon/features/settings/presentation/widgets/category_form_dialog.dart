import 'package:flutter/material.dart';
import 'package:pos/core/data/option_item.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Result of the Add / Edit category dialog.
typedef CategoryForm = ({String label, String description, bool active});

/// Add / Edit category like the web: name, description, active.
Future<CategoryForm?> showCategoryForm(
  BuildContext context, {
  OptionItem? current,
}) async {
  final t = AppLocalizations.of(context);
  final name = TextEditingController(text: current?.label);
  final desc = TextEditingController(text: current?.description);
  var active = current?.active ?? true;
  var showError = false;
  final result = await showDialog<CategoryForm>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(current == null ? t.categoryAdd : t.categoryEdit),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: t.categoryLabel,
                  errorText: showError ? t.commonRequired : null,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: desc,
                maxLines: 2,
                decoration: InputDecoration(labelText: t.commonDescription),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.commonActive),
                value: active,
                onChanged: (v) => setState(() => active = v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () {
              if (name.text.trim().isEmpty) {
                setState(() => showError = true);
                return;
              }
              Navigator.pop(ctx, (
                label: name.text.trim(),
                description: desc.text.trim(),
                active: active,
              ));
            },
            child: Text(t.save),
          ),
        ],
      ),
    ),
  );
  name.dispose();
  desc.dispose();
  return result;
}
