import 'package:flutter/material.dart';
import 'pages/transactions_mobile_screen.dart';
import 'pages/transactions_pipeline_screen.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return const TransactionsMobileScreen();
        }
        return const TransactionsPipelineScreen();
      },
    );
  }
}
