import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/model_transaction.dart';
import '../river_states/currencyProvider.dart';

class ItemTransaction extends StatelessWidget {
  final ModelTransaction transaction;

  const ItemTransaction({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';
    final usdCourse = context.watch<CurrencyProvider>().usdCourse;
    
    double amountUsd = 0;
    if (usdCourse > 0) {
      amountUsd = transaction.amount / usdCourse;
    }

    final String displayTitle = transaction.title?.isNotEmpty == true 
        ? transaction.title! 
        : transaction.category;
        
    final String displayCategory = transaction.title?.isNotEmpty == true 
        ? transaction.category 
        : '';

    final formattedDate = DateFormat('dd.MM.yyyy HH:mm').format(transaction.date);

    // Modern color choices
    final Color activeColor = isIncome ? const Color(0xFF10B981) : const Color(0xFFE11D48);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: activeColor.withOpacity(0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isIncome ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
          color: activeColor,
          size: 20,
        ),
      ),
      title: Text(
        displayTitle,
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          color: Color(0xFF2E1A1C),
          fontSize: 15,
          letterSpacing: -0.3,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4.0),
        child: Text(
          displayCategory.isNotEmpty ? '$displayCategory • $formattedDate' : formattedDate,
          style: TextStyle(
            color: const Color(0xFF2E1A1C).withOpacity(0.4),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            "${isIncome ? '+' : '-'}${transaction.amount.toStringAsFixed(2)}",
            style: TextStyle(
              color: activeColor,
              fontWeight: FontWeight.w900,
              fontSize: 16,
              letterSpacing: -0.5,
            ),
          ),
          if (usdCourse > 0)
            Padding(
              padding: const EdgeInsets.only(top: 2.0),
              child: Text(
                "≈ \$${amountUsd.toStringAsFixed(2)}",
                style: TextStyle(
                  color: const Color(0xFF2E1A1C).withOpacity(0.3),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
