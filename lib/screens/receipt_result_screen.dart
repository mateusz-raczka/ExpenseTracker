import 'package:flutter/material.dart';
import 'package:flutter_application/models/requests/transaction_create_request.dart';
import 'package:flutter_application/screens/scan_screen.dart';
import 'package:flutter_application/screens/transactions_screen.dart';
import 'package:flutter_application/services/category_service.dart';
import 'package:flutter_application/services/transaction_method_service.dart';
import 'package:flutter_application/services/transaction_service.dart';
import 'package:receipt_recognition/receipt_recognition.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReceiptResultScreen extends StatefulWidget {
  final RecognizedReceipt receipt;

  const ReceiptResultScreen({super.key, required this.receipt});

  @override
  State<ReceiptResultScreen> createState() => _ReceiptResultScreenState();
}

class _ReceiptResultScreenState extends State<ReceiptResultScreen> {
  final _transactionService = TransactionService();
  final _categoryService = CategoryService();
  final _transactionMethodService = TransactionMethodService();
  bool _isLoading = false;
  String _currencyName = 'PLN';

  @override
  void initState() {
    super.initState();
    _loadCurrencyName();
  }

  Future<void> _loadCurrencyName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currencyName = prefs.getString('currencyName') ?? 'PLN';
    });
  }

  Future<void> _addExpense() async {
    setState(() => _isLoading = true);
    try {
      final total = widget.receipt.total?.value ?? 0.0;

      final prefs = await SharedPreferences.getInstance();
      final savedCurrency = prefs.getString('currencyId') ?? '';

      final unknownCategory = await _categoryService.getAllCategories()
          .then((categories) => categories.firstWhere(
                (c) => c.name.toLowerCase() == 'unknown',
              ));
      final unknownTransactionMethod = await _transactionMethodService.getAllTransactionMethods()
          .then((methods) => methods.firstWhere(
                (m) => m.name.toLowerCase() == 'unknown',
              ));

      final request = TransactionCreateRequest(
        value: total.toDouble(),
        isExpense: true,
        categoryId: unknownCategory.id,
        currencyTypeId: savedCurrency,
        transactionMethodId: unknownTransactionMethod.id,
      );

      await _transactionService.createTransaction(request);

      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => TransactionsScreen()),
        (route) => false,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _retry() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ScanScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalValue = widget.receipt.total?.formattedValue ?? '0.00';

    return Scaffold(
      appBar: AppBar(title: const Text('Receipt Summary')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text(
                '$totalValue $_currencyName',
                style: const TextStyle(fontSize: 28, color: Colors.green),
              ),
              const SizedBox(height: 40),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                Column(
                  children: [
                    ElevatedButton(
                      onPressed: _addExpense,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 16),
                      ),
                      child: const Text('Accept'),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: _retry,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.redAccent),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 16),
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
