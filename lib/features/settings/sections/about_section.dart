import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/l10n/l10n.dart';
import '../../../app/providers/update_providers.dart';
import '../../../app/widgets/card_section.dart';
import '../widgets/settings_row.dart';
import 'update_check_row.dart';
import 'version_row.dart';

final sourceUrl = Uri.parse('https://github.com/Brzjomo/ebb');
final upstreamUrl = Uri.parse('https://github.com/unofn/ebb');

/// Version (and a newer one, if found), whether to look for new ones,
/// license, source repositories and author attribution.
class AboutSection extends ConsumerWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final version = versionLabel(
      ref.watch(appVersionProvider).value ?? '',
      ref.watch(appBuildNumberProvider).value ?? '',
    );
    return CardSection(
      title: l10n.settingsAbout,
      children: [
        const VersionRow(),
        const UpdateCheckRow(),
        SettingsRow(
          label: l10n.settingsLicense,
          value: 'GPL-3.0',
          // 系统自带的许可页：Ebb 自己和所有依赖的许可。
          onTap: () => showLicensePage(
            context: context,
            applicationName: l10n.appTitle,
            applicationVersion: version,
          ),
        ),
        SettingsRow(
          label: l10n.settingsSource,
          hint: 'Brzjomo/ebb',
          value: 'GitHub',
          onTap: () => launchUrl(sourceUrl),
        ),
        SettingsRow(
          label: l10n.settingsForkAuthor,
          hint: 'brzjomo@gmail.com',
          value: 'Brzjomo',
          chevron: false,
        ),
        SettingsRow(
          label: l10n.settingsUpstreamRepo,
          hint: 'unofn/ebb',
          value: 'GitHub',
          onTap: () => launchUrl(upstreamUrl),
        ),
        SettingsRow(
          label: l10n.settingsOriginalAuthor,
          value: 'Uno (unofn)',
          chevron: false,
        ),
      ],
    );
  }
}
