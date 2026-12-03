import 'package:flutter/material.dart';

/// `selectedItemBuilder` for narrow dropdowns (two filters in one row):
/// the chosen value shrinks to fit instead of showing "அனை…".
/// [labels] must be in the same order as the dropdown's items.
DropdownButtonBuilder fittedSelected(List<String> labels) =>
    (context) => [
      for (final label in labels)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, maxLines: 1),
          ),
        ),
    ];
