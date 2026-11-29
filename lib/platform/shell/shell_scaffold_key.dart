import 'package:flutter/material.dart';

/// Key of the home shell Scaffold, so any tab header can open its drawer.
final GlobalKey<ScaffoldState> shellScaffoldKey = GlobalKey<ScaffoldState>(
  debugLabel: 'homeShell',
);
