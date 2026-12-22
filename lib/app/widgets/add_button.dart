import 'package:flutter/material.dart';

import '../theme/ebb_type.dart';

/// Outlined 「＋ [label]」 button shared by section headers and empty card
/// rows, with symmetric padding and even leading so the icon and text stay
/// centered inside the pressed highlight.
class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      backgroundColor: Colors.transparent,
      alignment: Alignment.center,
      minimumSize: const Size(0, 36),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: EbbType.small.copyWith(fontWeight: EbbType.strong),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: 4,
      children: [
        const Icon(Icons.add, size: 16),
        Text(
          label,
          textHeightBehavior: const TextHeightBehavior(
            leadingDistribution: TextLeadingDistribution.even,
          ),
        ),
      ],
    ),
  );
}
