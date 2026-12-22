import '../../../data/database.dart';
import '../../../data/enums.dart';
import '../../billing/cycle.dart';
import '../../rates/domain/exchange_rates.dart';
import 'billing_anchor.dart';
import 'due_payment.dart';

/// Past charge dates for a newly created recurring subscription, from its
/// first billable day ([trialEndsOn] when set, else [start]) through
/// [today]. Stops strictly before [nextDate] when [nextDate] is today or
/// earlier so `autoPayments` or manual confirmation still owns that day.
List<DateTime> backfillDates({
  required DateTime start,
  required Cycle cycle,
  DateTime? trialEndsOn,
  DateTime? nextDate,
  required DateTime today,
}) {
  final anchor = trialEndsOn ?? start;
  final through = switch (nextDate) {
    final next? when !next.isAfter(today) => next.subtract(
      const Duration(days: 1),
    ),
    _ => today,
  };
  if (anchor.isAfter(through)) return const [];
  return dueDates(anchor, cycle, from: anchor, through: through).toList();
}

/// Builds `auto` payments for [backfillDates] of a newly created [sub],
/// honoring trials, intro offers and shares, at [rates].
List<PaymentsCompanion> backfillPayments(
  Subscription sub, {
  required DateTime today,
  required ExchangeRates rates,
}) {
  final start = sub.startDate;
  final cycle = sub.cycle;
  if (sub.deleted ||
      sub.kind != SubscriptionKind.recurring ||
      start == null ||
      cycle == null) {
    return const [];
  }
  final dates = backfillDates(
    start: start,
    cycle: cycle,
    trialEndsOn: sub.trialEndsOn,
    nextDate: sub.nextDate,
    today: today,
  );
  return [
    for (final date in dates) ?duePayment(sub, date, PaymentOrigin.auto, rates),
  ];
}
