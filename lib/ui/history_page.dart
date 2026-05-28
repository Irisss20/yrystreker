import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/model_transaction.dart';
import '../components/item_transaction.dart';
import '../components/my_gradient.dart';
import '../components/deleteAlertDialog.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  IconData _getCategoryIcon(String category) {
    final cat = category.toLowerCase();
    if (cat.contains('еда') || cat.contains('продукт') || cat.contains('кафе')) return Icons.restaurant_rounded;
    if (cat.contains('машина') || cat.contains('авто') || cat.contains('такси')) return Icons.directions_car_rounded;
    if (cat.contains('зарплат') || cat.contains('работа')) return Icons.account_balance_wallet_rounded;
    if (cat.contains('аптек') || cat.contains('здоров')) return Icons.local_hospital_rounded;
    if (cat.contains('развлеч') || cat.contains('кино')) return Icons.confirmation_number_rounded;
    if (cat.contains('покупк') || cat.contains('шопинг')) return Icons.shopping_bag_rounded;
    if (cat.contains('дом') || cat.contains('аренд')) return Icons.home_rounded;
    return Icons.grid_view_rounded;
  }


  @override
  Widget build(BuildContext context) {
    final Box<ModelTransaction> transactionBox = Hive.box<ModelTransaction>('history');

    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F9),
      appBar: AppBar(
        title: const Text("Категории"),
        centerTitle: true,
      ),
      body: ValueListenableBuilder(
        valueListenable: transactionBox.listenable(),
        builder: (context, Box<ModelTransaction> box, _) {
          final transactions = box.values.toList();
          if (transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.folder_open_rounded, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text("Категории не найдены", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }

          final Map<String, List<ModelTransaction>> grouped = {};
          for (var tx in transactions) {
            final cat = tx.category.trim().isEmpty ? 'Без категории' : tx.category.trim();
            grouped.putIfAbsent(cat, () => []).add(tx);
          }
          final categories = grouped.keys.toList();

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final catName = categories[index];
              final catTransactions = grouped[catName]!;
              double catSum = 0;
              for (var tx in catTransactions) {
                catSum += (tx.type == 'income' ? tx.amount : -tx.amount);
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFF1F1F1)),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFFE11D48).withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: ListTile(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => CategoryDetailPage(categoryName: catName))),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE11D48).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(_getCategoryIcon(catName), color: const Color(0xFFE11D48)),
                  ),
                  title: Text(catName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF2E1A1C), letterSpacing: -0.3)),
                  subtitle: Text("${catTransactions.length} транзакций", style: TextStyle(color: Colors.black.withOpacity(0.4), fontSize: 13, fontWeight: FontWeight.w600)),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        "${catSum > 0 ? '+' : ''}${catSum.toStringAsFixed(2)}",
                        style: TextStyle(
                          color: catSum > 0 ? const Color(0xFF10B981) : (catSum < 0 ? const Color(0xFFE11D48) : Colors.grey),
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                      const Text("KGS", style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class CategoryDetailPage extends StatelessWidget {
  final String categoryName;
  const CategoryDetailPage({super.key, required this.categoryName});

  @override
  Widget build(BuildContext context) {
    final Box<ModelTransaction> transactionBox = Hive.box<ModelTransaction>('history');
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F9),
      appBar: AppBar(title: Text(categoryName)),
      body: ValueListenableBuilder(
        valueListenable: transactionBox.listenable(),
        builder: (context, Box<ModelTransaction> box, _) {
          final catTransactions = box.values
              .where((tx) => (tx.category.trim().isEmpty ? 'Без категории' : tx.category.trim()) == categoryName)
              .toList().reversed.toList();

          if (catTransactions.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) => Navigator.pop(context));
            return const SizedBox();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: catTransactions.length,
            itemBuilder: (context, index) {
              final tx = catTransactions[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFF1F1F1)),
                  boxShadow: [BoxShadow(color: const Color(0xFFE11D48).withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => showTransactionDetailsDialog(context: context, transaction: tx),
                  onLongPress: () => deleteAcceptDialog(context: context, modelTransaction: tx),
                  child: ItemTransaction(transaction: tx),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
