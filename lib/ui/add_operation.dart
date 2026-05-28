import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/model_transaction.dart';
import '../river_states/local_sum_provider.dart';
import '../river_states/currencyProvider.dart';
import '../components/my_gradient.dart';

class AddOperationPage extends StatefulWidget {
  const AddOperationPage({super.key});

  @override
  State<AddOperationPage> createState() => _AddOperationPageState();
}

class _AddOperationPageState extends State<AddOperationPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _commentController = TextEditingController();
  
  String _selectedType = 'outcome'; 
  double _convertedUsd = 0.0;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_updateUsdConversion);
  }

  void _updateUsdConversion() {
    final usdCourse = context.read<CurrencyProvider>().usdCourse;
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    if (usdCourse > 0) {
      setState(() {
        _convertedUsd = amount / usdCourse;
      });
    }
  }

  void _saveTransaction() {
    if (_formKey.currentState!.validate()) {
      final transaction = ModelTransaction(
        id: const Uuid().v4(),
        type: _selectedType,
        amount: double.parse(_amountController.text),
        category: _categoryController.text.trim(),
        date: DateTime.now(),
        comment: _commentController.text.trim(),
        title: _titleController.text.trim(),
      );

      final box = Hive.box<ModelTransaction>('history');
      box.add(transaction);

      Provider.of<LocalSumProvider>(context, listen: false).refresh();
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _categoryController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F9),
      appBar: AppBar(
        title: const Text("Новая запись"),
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    const SizedBox(height: 20),
                    _buildTypeSelector(),
                    const SizedBox(height: 32),
                    _buildAmountField(),
                    const SizedBox(height: 32),
                    _buildSectionLabel("ДЕТАЛИ ОПЕРАЦИИ"),
                    const SizedBox(height: 16),
                    _buildInputField(
                      controller: _titleController,
                      label: "Название транзакции",
                      hint: "Завтрак, Такси, Кофе...",
                      icon: Icons.edit_note_rounded,
                    ),
                    const SizedBox(height: 16),
                    _buildCategoryField(),
                    const SizedBox(height: 16),
                    _buildInputField(
                      controller: _commentController,
                      label: "Дополнительный комментарий",
                      hint: "Опционально",
                      icon: Icons.chat_bubble_outline_rounded,
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
              _buildBottomButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w900,
        color: const Color(0xFF2E1A1C).withOpacity(0.35),
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      height: 56,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFEAE5E5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _buildTypeItem('income', 'Доход', const Color(0xFF10B981)),
          _buildTypeItem('outcome', 'Расход', const Color(0xFFE11D48)),
        ],
      ),
    );
  }

  Widget _buildTypeItem(String type, String label, Color activeColor) {
    final bool isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedType = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isSelected
                ? [BoxShadow(color: const Color(0xFFE11D48).withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? activeColor : Colors.black54,
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountField() {
    return Column(
      children: [
        TextFormField(
          controller: _amountController,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: -1, color: Color(0xFF2E1A1C)),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: "0.00",
            hintStyle: TextStyle(color: const Color(0xFF2E1A1C).withOpacity(0.15)),
            border: InputBorder.none,
            suffixText: "KGS",
            suffixStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF2E1A1C).withOpacity(0.3)),
          ),
          validator: (value) => (value == null || value.isEmpty) ? 'Укажите сумму' : null,
        ),
        if (_convertedUsd > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFE11D48).withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "≈ \$${_convertedUsd.toStringAsFixed(2)} USD",
              style: const TextStyle(color: Color(0xFFE11D48), fontWeight: FontWeight.w800, fontSize: 13),
            ),
          ),
      ],
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F1F1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2E1A1C)),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFFE11D48)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildCategoryField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF1F1F1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Autocomplete<String>(
        optionsBuilder: (textEditingValue) {
          final box = Hive.box<ModelTransaction>('history');
          final existing = box.values.map((tx) => tx.category).toSet().toList();
          if (textEditingValue.text.isEmpty) return existing;
          return existing.where((opt) => opt.toLowerCase().contains(textEditingValue.text.toLowerCase()));
        },
        onSelected: (selection) => _categoryController.text = selection,
        fieldViewBuilder: (context, textEditingController, focusNode, onFieldSubmitted) {
          if (textEditingController.text != _categoryController.text) {
            textEditingController.text = _categoryController.text;
          }
          textEditingController.addListener(() => _categoryController.text = textEditingController.text);
          return TextFormField(
            controller: textEditingController,
            focusNode: focusNode,
            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2E1A1C)),
            decoration: InputDecoration(
              labelText: "Категория",
              prefixIcon: const Icon(Icons.category_rounded, color: Color(0xFFE11D48)),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none),
              filled: true,
              fillColor: Colors.white,
            ),
            validator: (value) => (value == null || value.isEmpty) ? 'Выберите категорию' : null,
          );
        },
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, -10))],
      ),
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          gradient: myGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE11D48).withOpacity(0.25),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _saveTransaction,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: const Text(
            "Сохранить запись",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
