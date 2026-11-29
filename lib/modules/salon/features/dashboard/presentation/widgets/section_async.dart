import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Loading / error / empty / data for one dashboard section.
/// A failing section shows a small retry; the other sections keep working.
class SectionAsync<T> extends StatelessWidget {
  const SectionAsync({
    super.key,
    required this.value,
    required this.onRetry,
    required this.builder,
    this.isEmpty,
    this.loadingHeight = 160,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;
  final bool Function(T data)? isEmpty;
  final double loadingHeight;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return value.when(
      skipLoadingOnReload: false,
      loading: () => SizedBox(
        height: loadingHeight,
        child: const LoadingView(itemCount: 2),
      ),
      error: (_, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                t.dashSectionError,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
              ),
              TextButton(onPressed: onRetry, child: Text(t.retry)),
            ],
          ),
        ),
      ),
      data: (d) {
        if (isEmpty?.call(d) ?? false) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Center(
              child: Text(
                t.dashSectionEmpty,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.inkMuted,
                ),
              ),
            ),
          );
        }
        return builder(d);
      },
    );
  }
}
