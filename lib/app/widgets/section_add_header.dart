import 'package:flutter/material.dart';

import '../theme/ebb_colors.dart';
import '../theme/ebb_type.dart';
import 'add_button.dart';

/// A card title (with optional [count] beside it) and a right-aligned
/// [AddButton] once the card has content ([onAdd] not null).
class SectionAddHeader extends StatelessWidget {
  const SectionAddHeader({
    super.key,
    required this.title,
    this.count,
    required this.addLabel,
    this.onAdd,
  });

  final String title;
  final String? count;
  final String addLabel;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = EbbType.small.copyWith(fontWeight: EbbType.strong);
    final row = Row(
      crossAxisAlignment: onAdd == null
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      spacing: 8,
      children: [
        Expanded(
          child: Row(
            children: [
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style.copyWith(color: c.ink2),
                  ),
                ),
              ),
              if (count case final count?)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Text(
                    count,
                    style: EbbType.small.tabular.copyWith(color: c.ink2),
                  ),
                ),
            ],
          ),
        ),
        if (onAdd case final onAdd?)
          AddButton(label: addLabel, onPressed: onAdd),
      ],
    );
    // 空态标题行高 18、离卡片 8；有按钮时按钮高 36，下方留 8。
    return onAdd == null
        ? SizedBox(height: 26, child: row)
        : Padding(padding: const EdgeInsets.only(bottom: 8), child: row);
  }
}
