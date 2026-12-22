import 'package:flutter/material.dart';

import '../../../../app/theme/ebb_colors.dart';
import '../../../../data/database.dart';
import '../../../rates/domain/exchange_rates.dart';
import 'payment_edit_form.dart';

/// Opens a bottom sheet to edit [payment]'s date and amount, or delete it.
Future<void> showPaymentEditSheet(BuildContext context, Payment payment) =>
    _showSheet(context, PaymentEditForm(payment: payment));

/// Opens a bottom sheet to record a new manual payment for [subscription].
Future<void> showAddPaymentSheet(
  BuildContext context, {
  required Subscription subscription,
  required ExchangeRates rates,
}) => _showSheet(
  context,
  PaymentEditForm.create(subscription: subscription, rates: rates),
);

Future<void> _showSheet(BuildContext context, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(child: SingleChildScrollView(child: child)),
      ),
    );
