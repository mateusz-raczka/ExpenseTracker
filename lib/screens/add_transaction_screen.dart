import 'package:flutter/material.dart';
import 'package:flutter_application/models/requests/transaction_create_request.dart';
import 'package:flutter_application/services/category_service.dart';
import 'package:flutter_application/services/transaction_method_service.dart';
import 'package:flutter_application/services/transaction_service.dart';
import 'package:flutter_application/models/responses/category_response.dart';
import 'package:flutter_application/models/responses/transaction_method_response.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddTransactionScreen extends StatefulWidget {
  final bool isExpense;

  const AddTransactionScreen({required this.isExpense, Key? key})
    : super(key: key);

  @override
  _AddTransactionScreenState createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _valueController = TextEditingController();

  CategoryResponse? _selectedCategory;
  TransactionMethodResponse? _selectedMethod;

  List<CategoryResponse> _categories = [];
  List<TransactionMethodResponse> _transactionMethods = [];

  final TransactionService _transactionService = TransactionService();
  final TransactionMethodService _transactionMethodService =
      TransactionMethodService();
  final CategoryService _categoryService = CategoryService();

  @override
  void initState() {
    super.initState();
    _loadDropdownData();
  }

  Future<void> _loadDropdownData() async {
    try {
      if (widget.isExpense) {
        _categories = await _categoryService.getAllCategories();
      }

      _transactionMethods =
          await _transactionMethodService.getAllTransactionMethods();
      setState(() {});
    } catch (e) {
      print('Error fetching dropdown data: $e');
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() &&
        (_selectedCategory != null || !widget.isExpense) &&
        _selectedMethod != null) {
      final prefs = await SharedPreferences.getInstance();
      final savedCurrencyId = prefs.getString('currencyId');
      final request = TransactionCreateRequest(
        value: double.parse(_valueController.text),
        isExpense: widget.isExpense,
        categoryId: widget.isExpense ? _selectedCategory!.id : null,
        currencyTypeId: savedCurrencyId ?? "",
        transactionMethodId: _selectedMethod!.id,
      );

      final response = await _transactionService.createTransaction(request);
      _showSnackbar(response != null);
      if (response != null) Navigator.pop(context, response);
    }
  }

  void _showSnackbar(bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '${widget.isExpense ? 'Expense' : 'Income'} added successfully'
              : 'Failed to add transaction',
        ),
        backgroundColor: success ? Colors.green.shade500 : Colors.red.shade500,
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade800),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.blueAccent),
      ),
    );
  }

  Widget _buildInputField(
    String label,
    TextEditingController controller,
    TextInputType keyboardType,
    String? Function(String?) validator,
  ) {
    return TextFormField(
      controller: controller,
      decoration: _inputDecoration(label),
      keyboardType: keyboardType,
      validator: validator,
    );
  }

  Widget _buildDropdownField<T>({
    required T? selectedValue,
    required List<T> items,
    required String label,
    required ValueChanged<T?> onChanged,
    required String Function(T) displayName,
  }) {
    return DropdownButtonFormField<T>(
      value: selectedValue,
      decoration: _inputDecoration(label),
      items:
          items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    displayName(item),
                    style: TextStyle(color: Colors.grey.shade800),
                  ),
                ),
              )
              .toList(),
      onChanged: onChanged,
      dropdownColor: Colors.blue.shade50,
      validator:
          (value) => value == null ? 'Choose a ${label.toLowerCase()}' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(widget.isExpense ? 'Add Expense' : 'Add Income'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildInputField(
                'Value',
                _valueController,
                TextInputType.numberWithOptions(decimal: true),
                (value) =>
                    value == null || value.isEmpty ? 'Enter a value' : null,
              ),
              if (widget.isExpense) ...[
                SizedBox(height: 16),
                _buildDropdownField<CategoryResponse>(
                  selectedValue: _selectedCategory,
                  items: _categories,
                  label: 'Category',
                  onChanged: (val) => setState(() => _selectedCategory = val),
                  displayName: (category) => category.name,
                ),
              ],
              SizedBox(height: 16),
              _buildDropdownField<TransactionMethodResponse>(
                selectedValue: _selectedMethod,
                items: _transactionMethods,
                label: 'Payment Method',
                onChanged: (val) => setState(() => _selectedMethod = val),
                displayName: (method) => method.name,
              ),
              SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    elevation: 3,
                  ),
                  child: Text(widget.isExpense ? 'Add Expense' : 'Add Income'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
