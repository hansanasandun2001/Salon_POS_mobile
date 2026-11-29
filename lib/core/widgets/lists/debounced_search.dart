import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pos/core/widgets/app_search_bar.dart';

/// Search field that reports the text 400 ms after the user stops typing,
/// so we do not call the server on every key press.
class DebouncedSearch extends StatefulWidget {
  const DebouncedSearch({
    super.key,
    required this.hint,
    required this.onChanged,
  });

  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<DebouncedSearch> createState() => _DebouncedSearchState();
}

class _DebouncedSearchState extends State<DebouncedSearch> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppSearchBar(
      hint: widget.hint,
      onChanged: (v) {
        _timer?.cancel();
        _timer = Timer(
          const Duration(milliseconds: 400),
          () => widget.onChanged(v.trim()),
        );
      },
    );
  }
}
