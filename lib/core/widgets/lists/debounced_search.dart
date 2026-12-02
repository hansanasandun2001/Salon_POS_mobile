import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pos/core/widgets/app_search_bar.dart';

/// Search field that reports the text 400 ms after the user stops typing,
/// so we do not call the server on every key press. [initialValue] fills
/// the field (deep links such as `customers?q=...`).
class DebouncedSearch extends StatefulWidget {
  const DebouncedSearch({
    super.key,
    required this.hint,
    required this.onChanged,
    this.initialValue = '',
    this.delay = const Duration(milliseconds: 400),
  });

  final String hint;
  final ValueChanged<String> onChanged;
  final String initialValue;
  final Duration delay;

  @override
  State<DebouncedSearch> createState() => _DebouncedSearchState();
}

class _DebouncedSearchState extends State<DebouncedSearch> {
  late final _controller = TextEditingController(text: widget.initialValue);
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppSearchBar(
      hint: widget.hint,
      controller: _controller,
      onChanged: (v) {
        _timer?.cancel();
        _timer = Timer(widget.delay, () => widget.onChanged(v.trim()));
      },
    );
  }
}
