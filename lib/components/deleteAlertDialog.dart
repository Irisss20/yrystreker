import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/model_transaction.dart';
import '../river_states/local_sum_provider.dart';

Future<void> deleteAcceptDialog({
  required BuildContext context,
  required ModelTransaction modelTransaction,
}) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Удалить операцию?',
          style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2E1A1C), letterSpacing: -0.5),
        ),
        content: const Text(
          'Вы действительно хотите удалить эту запись из истории? Это действие нельзя отменить.',
          style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w500),
        ),
        actions: <Widget>[
          TextButton(
            child: const Text(
              'Отмена',
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w800),
            ),
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            child: const Text(
              'Удалить',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ),
            onPressed: () async {
              await modelTransaction.delete();
              if (context.mounted) {
                Provider.of<LocalSumProvider>(context, listen: false).refresh();
                Navigator.of(dialogContext).pop();
              }
            },
          ),
        ],
      );
    },
  );
}

Future<void> showTransactionDetailsDialog({
  required BuildContext context,
  required ModelTransaction transaction,
}) async {
  final isIncome = transaction.type == 'income';
  final formattedDate = DateFormat('dd.MM.yyyy HH:mm').format(transaction.date);
  final Color activeColor = isIncome ? const Color(0xFF10B981) : const Color(0xFFE11D48);

  return showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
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
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                transaction.title?.isNotEmpty == true ? transaction.title! : transaction.category,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Color(0xFF2E1A1C), letterSpacing: -0.5),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(color: Colors.black12),
            _buildDetailRow('Сумма', '${transaction.amount.toStringAsFixed(2)} KGS', valueColor: activeColor, isBold: true),
            _buildDetailRow('Тип операции', isIncome ? 'Доход' : 'Расход'),
            _buildDetailRow('Категория', transaction.category),
            _buildDetailRow('Дата создания', formattedDate),
            if (transaction.comment.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text('КОММЕНТАРИЙ', style: TextStyle(color: const Color(0xFF2E1A1C).withOpacity(0.3), fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBF8F8),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE11D48).withOpacity(0.05)),
                ),
                child: Text(
                  transaction.comment,
                  style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Color(0xFF2E1A1C), fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ],
        ),
        actions: <Widget>[
          TextButton(
            child: const Text('Удалить', style: TextStyle(color: Color(0xFFE11D48), fontWeight: FontWeight.w800)),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              deleteAcceptDialog(context: context, modelTransaction: transaction);
            },
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text('Закрыть', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
          ),
        ],
      );
    },
  );
}

Widget _buildDetailRow(String label, String value, {Color? valueColor, bool isBold = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: const Color(0xFF2E1A1C).withOpacity(0.4), fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.w900 : FontWeight.w700,
              color: valueColor ?? const Color(0xFF2E1A1C),
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}
