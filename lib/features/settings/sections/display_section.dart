import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/l10n/l10n.dart';
import '../../../app/providers/repository_providers.dart';
import '../../../app/widgets/card_section.dart';
import '../settings_providers.dart';
import '../widgets/settings_row.dart';

/// Display preferences, such as showing subscription plans on the home list.
class DisplaySection extends ConsumerWidget {
  const DisplaySection({super.key});

  Future<void> _setShowPlan(WidgetRef ref, bool on) =>
      ref.read(localSettingsProvider).setShowPlanInList(on);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final showPlan = ref.watch(showPlanInListProvider).value ?? true;
    return CardSection(
      title: l10n.settingsDisplay,
      children: [
        MergeSemantics(
          child: SettingsRow(
            label: l10n.settingsShowPlan,
            hint: l10n.settingsShowPlanHint,
            onTap: () => _setShowPlan(ref, !showPlan),
            trailing: Switch(
              value: showPlan,
              onChanged: (value) => _setShowPlan(ref, value),
            ),
          ),
        ),
      ],
    );
  }
}
