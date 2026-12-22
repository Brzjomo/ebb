import 'package:flutter/material.dart';

import '../theme/ebb_colors.dart';
import '../theme/ebb_type.dart';

/// An empty card row: [text] on the left and an outlined 「＋ [addLabel]」
/// button on the right.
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
          OutlinedButton(
            onPressed: onAdd,
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.transparent,
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: EbbType.small.copyWith(fontWeight: EbbType.strong),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                const Icon(Icons.add, size: 16),
                Text(addLabel),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
