import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/l10n/l10n.dart';
import '../../../../app/providers/repository_providers.dart';
import '../../../../app/theme/ebb_colors.dart';
import '../../../../app/theme/ebb_type.dart';
import '../../../../app/widgets/confirm_dialog.dart';
import '../../../../data/database.dart';
import '../edit/fields/date_field.dart';
import '../edit/fields/form_text_field.dart';
import '../edit/fields/labeled_field.dart';
import '../edit/form/amount_input.dart';

/// Form inside `showPaymentEditSheet`: date, amount, delete and save.
class PaymentEditForm extends ConsumerStatefulWidget {
  const PaymentEditForm({super.key, required this.payment});

  final Payment payment;

  @override
  ConsumerState<PaymentEditForm> createState() => _PaymentEditFormState();
}

class _PaymentEditFormState extends ConsumerState<PaymentEditForm> {
  late DateTime _paidOn = widget.payment.paidOn;
  late String _amount = minorInput(
    widget.payment.amountMinor,
    widget.payment.currency,
  );
  String? _error;
  bool _saving = false;

  Future<void> _save() async {
    final minor = parseMinor(_amount, widget.payment.currency);
    if (minor == null || minor < 0) {
      return setState(() => _error = context.l10n.editErrorAmount);
    }
    await _run(
      () => ref
          .read(paymentRepositoryProvider)
          .update(widget.payment.id, paidOn: _paidOn, amountMinor: minor),
    );
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.detailDeletePaymentTitle,
      body: l10n.detailDeletePaymentBody,
      action: l10n.detailDelete,
    );
    if (!confirmed || !mounted) return;
    await _run(
      () => ref.read(paymentRepositoryProvider).delete(widget.payment.id),
    );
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
            l10n.detailEditPayment,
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
            label: l10n.detailPaymentAmount(widget.payment.currency),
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
