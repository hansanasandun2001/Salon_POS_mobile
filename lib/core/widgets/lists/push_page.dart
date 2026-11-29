import 'package:flutter/material.dart';

/// Opens a full-screen page above the home shell (no bottom nav), used for
/// detail and form pages. Returns what the page pops.
Future<T?> pushPage<T>(BuildContext context, Widget page) => Navigator.of(
  context,
  rootNavigator: true,
).push<T>(MaterialPageRoute<T>(builder: (_) => page));
