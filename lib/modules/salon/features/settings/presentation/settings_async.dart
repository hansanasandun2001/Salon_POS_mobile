import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Loading / error+retry / data states for a settings page that loads one
/// value with [provider]. [title] shows in the header while loading / failed.
class SettingsAsync<T> extends ConsumerWidget {
  const SettingsAsync({
    super.key,
    required this.provider,
    required this.title,
    required this.builder,
  });

  final FutureProvider<T> provider;
  final String title;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final async = ref.watch(provider);
    if (async.hasValue) return builder(async.requireValue);
    final back = IconButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () => Navigator.of(context).maybePop(),
    );
    return Scaffold(
      appBar: AppHeaderBar(title: title, leading: back),
      body: async.hasError
          ? ErrorView(
              message: errorText(context, async.error!),
              retryLabel: t.retry,
              onRetry: () => ref.invalidate(provider),
            )
          : const LoadingView(),
    );
  }
}
