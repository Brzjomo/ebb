import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart' show Value;
import 'package:ebb/core/local_date.dart';
import 'package:ebb/data/enums.dart';
import 'package:ebb/features/billing/cycle.dart';
import 'package:ebb/features/payments/domain/backfill_payments.dart';
import 'package:ebb/features/payments/domain/due_payment.dart';
import 'package:ebb/features/rates/domain/exchange_rates.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_subscription.dart';

void main() {
  final rates = ExchangeRates('CNY', rates: {'USD': Decimal.parse('0.125')});
  const monthly = Cycle(CycleUnit.month, 1);

  test('backfills monthly charges from start through today', () {
    final sub = fakeSubscription(
      startDate: utcDate(2026, 7, 1),
      nextDate: utcDate(2027, 1, 1),
    );
    final payments = backfillPayments(
      sub,
      today: utcDate(2026, 12, 23),
      rates: rates,
    );
    expect(payments.map((p) => p.paidOn.value), [
      utcDate(2026, 7, 1),
      utcDate(2026, 8, 1),
      utcDate(2026, 9, 1),
      utcDate(2026, 10, 1),
      utcDate(2026, 11, 1),
      utcDate(2026, 12, 1),
    ]);
    expect(payments.first.id.value, paymentIdFor(sub.id, utcDate(2026, 7, 1)));
    expect(payments.first.origin.value, PaymentOrigin.auto);
    expect(payments.first.baseCurrency.value, 'CNY');
  });

  test('stops strictly before nextDate when nextDate is today or earlier', () {
    expect(
      backfillDates(
        start: utcDate(2026, 7, 1),
        cycle: monthly,
        nextDate: utcDate(2026, 10, 1),
        today: utcDate(2026, 12, 23),
      ),
      [utcDate(2026, 7, 1), utcDate(2026, 8, 1), utcDate(2026, 9, 1)],
    );
    expect(
      backfillDates(
        start: utcDate(2026, 12, 23),
        cycle: monthly,
        nextDate: utcDate(2026, 12, 23),
        today: utcDate(2026, 12, 23),
      ),
      isEmpty,
    );
  });

  test('honors trial end, intro offer, share and rate', () {
    final sub =
        fakeSubscription(
          priceMinor: 3000,
          currency: 'USD',
          startDate: utcDate(2026, 7, 1),
          nextDate: utcDate(2027, 1, 15),
        ).copyWith(
          trialEndsOn: Value(utcDate(2026, 7, 15)),
          introPriceMinor: const Value(900),
          introEndsOn: Value(utcDate(2026, 9, 1)),
          myShareMinor: const Value(1000),
        );
    final payments = backfillPayments(
      sub,
      today: utcDate(2026, 10, 20),
      rates: rates,
    );
    expect(
      [for (final p in payments) (p.paidOn.value, p.amountMinor.value)],
      [
        (utcDate(2026, 7, 15), 300),
        (utcDate(2026, 8, 15), 300),
        (utcDate(2026, 9, 15), 1000),
        (utcDate(2026, 10, 15), 1000),
      ],
    );
    expect(payments.first.rateToBase.value, '0.125');
    // One-time / deleted / future start: nothing.
    expect(
      backfillPayments(
        sub.copyWith(kind: SubscriptionKind.oneTime),
        today: utcDate(2026, 10, 20),
        rates: rates,
      ),
      isEmpty,
    );
    expect(
      backfillPayments(
        sub.copyWith(deleted: true),
        today: utcDate(2026, 10, 20),
        rates: rates,
      ),
      isEmpty,
    );
  });
}
