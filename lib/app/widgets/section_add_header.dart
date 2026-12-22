import 'package:flutter/material.dart';

import '../theme/ebb_colors.dart';
import '../theme/ebb_type.dart';

/// A card title (with optional [count] beside it) and 「＋ [addLabel]」 on
/// the right once the card has content ([onAdd] not null).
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
    // 标题行高 18，离卡片 8；添加按钮占满这 26，点按范围大一些。
    return SizedBox(
      height: 26,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const Spacer(),
          if (onAdd != null)
            TextButton(
              onPressed: onAdd,
              style: TextButton.styleFrom(
                foregroundColor: c.accent,
                minimumSize: const Size(0, 26),
                padding: const EdgeInsets.fromLTRB(12, 0, 4, 8),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: style,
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
