import 'package:flutter/material.dart';
import '../../data/models/transaction_model.dart';
import '../screens/add_transaction_screen.dart';

class AddTransactionModal {
  const AddTransactionModal._();

  static Future<void> show(BuildContext context, {TransactionModel? initialTransaction}) {
    return AddTransactionScreen.navigate(context, initialTransaction: initialTransaction);
  }
}
