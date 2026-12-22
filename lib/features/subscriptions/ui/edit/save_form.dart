import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/job_providers.dart';
import '../../../../app/providers/rate_providers.dart';
import '../../../../app/providers/repository_providers.dart';
import '../../../../core/local_date.dart';
import '../../../../data/enums.dart';
import '../../../payments/domain/backfill_payments.dart';
import 'form/edit_form.dart';
import 'form/form_rows.dart';

/// Writes a valid [form]: a new active subscription when [id] is null
/// (backfilling past charges when [backfill] is true), else the form's
/// columns and tags of [id]. Then starts the jobs (without waiting) so due
/// payments and reminders follow at once.
Future<void> saveForm(
  WidgetRef ref,
  EditForm form,
  String? id, {
  bool backfill = false,
}) async {
  final repository = ref.read(subscriptionRepositoryProvider);
  final payments = ref.read(paymentRepositoryProvider);
  final rateRepo = ref.read(rateRepositoryProvider);
  final settings = ref.read(localSettingsProvider);
  final jobs = ref.read(appJobsProvider);
  final columns = columnsOf(form);
  if (id == null) {
    final newId = await repository.create(
      columns.copyWith(status: const Value(SubscriptionStatus.active)),
      tagIds: form.tagIds,
    );
    if (backfill &&
        form.recurring &&
        !(form.trial && form.trialEndsOn == null)) {
      final entry = await repository.watch(newId).first;
      if (entry != null) {
        final base = await settings.baseCurrency();
        final rates = await rateRepo.current(base);
        final past = backfillPayments(
          entry.subscription,
          today: today(),
          rates: rates,
        );
        if (past.isNotEmpty) await payments.insertNew(past);
      }
    }
  } else {
    await repository.update(id, columns, tagIds: form.tagIds);
  }
  unawaited(jobs.runAll());
}
