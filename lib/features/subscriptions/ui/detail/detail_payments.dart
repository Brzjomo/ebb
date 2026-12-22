import 'package:flutter/material.dart';

import '../../../../app/format/date_text.dart';
import '../../../../app/format/money_text.dart';
import '../../../../app/l10n/l10n.dart';
import '../../../../app/theme/ebb_colors.dart';
import '../../../../app/theme/ebb_type.dart';
import '../../../../app/widgets/surface_card.dart';
import '../../../../data/database.dart';
import '../../../payments/domain/payment_in_base.dart';
import '../../../rates/domain/exchange_rates.dart';
import 'payment_edit_sheet.dart';

/// Every payment, newest first, with its base-currency amount at the
/// rate recorded then (today's when none was); tap a row to edit or delete,
/// or 「＋ 添加」 to add a manual one.
class DetailPayments extends StatelessWidget {
  const DetailPayments({
    super.key,
    required this.subscription,
    required this.payments,
    required this.rates,
    required this.shared,
    required this.today,
  });

  final Subscription subscription;
  final List<Payment> payments;

  /// Today's, against the base currency.
  final ExchangeRates rates;

  /// Amounts are my share.
  final bool shared;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final small = EbbType.small.tabular.copyWith(color: c.ink2);
    final headerStyle = EbbType.small.tabular.copyWith(
      fontWeight: EbbType.strong,
      color: c.ink2,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 26,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    shared
                        ? l10n.detailPaymentHistoryShare
                        : l10n.detailPaymentHistory,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: headerStyle,
                  ),
                ),
              ),
              Text(l10n.detailPaymentCount(payments.length), style: small),
              const Spacer(),
              TextButton(
                onPressed: () => showAddPaymentSheet(
                  context,
                  subscription: subscription,
                  rates: rates,
                ),
                style: TextButton.styleFrom(
                  foregroundColor: c.accent,
                  minimumSize: const Size(0, 26),
                  padding: const EdgeInsets.fromLTRB(12, 0, 4, 8),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: headerStyle,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    const Icon(Icons.add, size: 16),
                    Text(l10n.detailPaymentAdd),
                  ],
                ),
              ),
            ],
          ),
        ),
        SurfaceCard(
          children: [
            if (payments.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.detailNoPayments, style: small),
              ),
            for (final p in payments)
              InkWell(
                onTap: () => showPaymentEditSheet(context, p),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          dayText(locale, p.paidOn, today),
                          style: EbbType.body.tabular.copyWith(color: c.ink),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            moneyText(p.amountMinor, p.currency),
                            style: EbbType.body.tabular.copyWith(
                              color: c.ink,
                              fontWeight: EbbType.strong,
                            ),
                          ),
                          if (_inBase(l10n, p) case final base?)
                            Text(base, style: small),
                        ],
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right, size: 18, color: c.ink3),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  String? _inBase(AppLocalizations l10n, Payment p) {
    if (p.currency.toUpperCase() == rates.base.toUpperCase()) return null;
    return switch (paymentInBase(p, rates)) {
      ConvertedAmount(:final minor) => l10n.homeApprox(
        moneyText(minor, rates.base),
      ),
      MissingRate() => null,
    };
  }
}
