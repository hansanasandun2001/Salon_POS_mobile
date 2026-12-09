import 'package:flutter_riverpod/flutter_riverpod.dart';

/// True while a task runs that must not be left half-way (POS payment).
/// The shell ignores the back button while it is true, so the cashier
/// always sees the result (receipt or error) and never pays twice.
class BlockingTask extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool running) => state = running;
}

final blockingTaskProvider = NotifierProvider<BlockingTask, bool>(
  BlockingTask.new,
);
