import 'package:flutter/material.dart';

import '../../../../../app/format/date_text.dart';
import '../../../../../app/l10n/l10n.dart';
import '../../../../../core/local_date.dart';
import '../../../../payments/domain/backfill_payments.dart';
import '../form/edit_form.dart';
import 'option_row.dart';

/// Switch to record past charges when a new recurring subscription starts
/// before today; null when there are no past charges to record.
Widget? backfillRow(
  BuildContext context, {
  required EditForm form,
  required bool value,
  required ValueChanged<bool> onChanged,
}) {
  final start = form.startDate;
  final cycle = form.cycle;
  if (!form.recurring ||
      start == null ||
      cycle == null ||
      (form.trial && form.trialEndsOn == null)) {
    return null;
  }
  final now = today();
  final dates = backfillDates(
    start: start,
    cycle: cycle,
    trialEndsOn: form.trial ? form.trialEndsOn : null,
    nextDate: form.nextDate,
    today: now,
  );
  if (dates.isEmpty) return null;
  final l10n = context.l10n;
  final locale = Localizations.localeOf(context).toLanguageTag();
  final first = dayText(locale, dates.first, now);
  final last = dayText(locale, dates.last, now);
  return OptionRow(
    label: l10n.editBackfillPayments,
    hint: dates.length == 1
        ? l10n.editBackfillHintSingle(first)
        : l10n.editBackfillHint(dates.length, first, last),
    value: value,
    onChanged: onChanged,
  );
}
