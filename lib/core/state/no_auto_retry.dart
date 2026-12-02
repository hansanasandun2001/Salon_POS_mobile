/// Retry policy for the app's `ProviderScope`: never retry automatically.
///
/// Riverpod 3 retries a failed provider on its own and keeps it in the
/// loading state meanwhile, so `AsyncValue.when` never reached `error:` and
/// pages (e.g. Settings > Shared Web) showed the skeleton forever. Every
/// screen has its own Retry button instead.
Duration? noAutoRetry(int retryCount, Object error) => null;
