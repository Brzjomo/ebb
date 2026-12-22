import 'package:flutter/material.dart';

import '../theme/ebb_colors.dart';
import '../theme/ebb_type.dart';
import 'add_button.dart';

/// An empty card row: [text] on the left and [AddButton] on the right.
class EmptyAddRow extends StatelessWidget {
  const EmptyAddRow({
    super.key,
    required this.text,
    required this.addLabel,
    required this.onAdd,
  });

  final String text;
  final String addLabel;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Text(text, style: EbbType.small.copyWith(color: c.ink2)),
          ),
          AddButton(label: addLabel, onPressed: onAdd),
        ],
      ),
    );
  }
}
