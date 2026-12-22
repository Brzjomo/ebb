import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/l10n/l10n.dart';
import '../../../../app/providers/repository_providers.dart';
import '../../../../app/theme/ebb_colors.dart';
import '../../../../app/theme/ebb_type.dart';
import '../../../../app/widgets/confirm_dialog.dart';
import '../../../../core/local_date.dart';
import '../../../../data/database.dart';
import '../../../rates/domain/exchange_rates.dart';
import '../edit/fields/date_field.dart';
import '../edit/fields/form_text_field.dart';
import '../edit/fields/labeled_field.dart';
import '../edit/form/amount_input.dart';

/// Form inside `showPaymentEditSheet` / `showAddPaymentSheet`: edits an
/// existing [payment], or adds a manual one for [subscription].
class PaymentEditForm extends ConsumerStatefulWidget {
  const PaymentEditForm({super.key, required Payment this.payment})
    : subscription = null,
      rates = null;

  const PaymentEditForm.create({
    super.key,
    required Subscription this.subscription,
    required ExchangeRates this.rates,
  }) : payment = null;

  final Payment? payment;
  final Subscription? subscription;
  final ExchangeRates? rates;

  @override
  ConsumerState<PaymentEditForm> createState() => _PaymentEditFormState();
}

class _PaymentEditFormState extends ConsumerState<PaymentEditForm> {
  String get _currency =>
      widget.payment?.currency ?? widget.subscription!.currency;

  late DateTime _paidOn = widget.payment?.paidOn ?? today();
  late String _amount = minorInput(
    widget.payment?.amountMinor ??
        (widget.subscription!.myShareMinor ?? widget.subscription!.priceMinor),
    _currency,
  );
  String? _error;
  bool _saving = false;

  Future<void> _save() async {
    final minor = parseMinor(_amount, _currency);
    if (minor == null || minor < 0) {
      return setState(() => _error = context.l10n.editErrorAmount);
    }
    final repo = ref.read(paymentRepositoryProvider);
    final existing = widget.payment;
    await _run(() async {
      if (existing != null) {
        await repo.update(existing.id, paidOn: _paidOn, amountMinor: minor);
      } else {
        final sub = widget.subscription!;
        final rates = widget.rates!;
        await repo.add(
          subscriptionId: sub.id,
          paidOn: _paidOn,
          amountMinor: minor,
          currency: _currency,
          rateToBase: rates.rateOf(_currency)?.toString(),
          baseCurrency: rates.base.toUpperCase(),
        );
      }
    });
  }

  Future<void> _delete() async {
    final existing = widget.payment!;
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.detailDeletePaymentTitle,
      body: l10n.detailDeletePaymentBody,
      action: l10n.detailDelete,
    );
    if (!confirmed || !mounted) return;
    await _run(() => ref.read(paymentRepositoryProvider).delete(existing.id));
  }

  Future<void> _run(Future<void> Function() write) async {
    setState(() => _saving = true);
    try {
      await write();
      if (mounted) Navigator.of(context).pop();
    } on Object {
      if (mounted) setState(() => _saving = false);
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.colors;
    final editing = widget.payment != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: c.lineStrong,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Text(
            editing ? l10n.detailEditPayment : l10n.detailAddPayment,
            style: EbbType.body.copyWith(
              color: c.ink,
              fontWeight: EbbType.strong,
            ),
          ),
          LabeledField(
            label: l10n.detailPaymentDate,
            child: DateField(
              value: _paidOn,
              onChanged: (date) => setState(() => _paidOn = date),
            ),
          ),
          LabeledField(
            label: l10n.detailPaymentAmount(_currency),
            error: _error,
            child: FormTextField(
              value: _amount,
              number: true,
              decimal: true,
              error: _error != null,
              onChanged: (text) => setState(() {
                _amount = text;
                _error = null;
              }),
            ),
          ),
          Row(
            spacing: 8,
            children: [
              if (editing)
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: c.danger),
                  onPressed: _saving ? null : _delete,
                  child: Text(l10n.detailDelete),
                ),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: _saving ? null : _save,
                  child: Text(
                    MaterialLocalizations.of(context).saveButtonLabel,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
