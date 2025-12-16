import 'package:flutter/material.dart';
import '../models/requests/category_budget_request.dart';
import '../models/responses/category_response.dart';
import '../models/responses/currency_type_response.dart';
import '../models/responses/period_type_response.dart';
import '../services/category_budget_service.dart';
import '../services/category_service.dart';
import '../services/currency_type_service.dart';
import '../services/period_type_service.dart';

class AddCategoryBudgetScreen extends StatefulWidget {
  @override
  _AddCategoryBudgetScreenState createState() => _AddCategoryBudgetScreenState();
}

class _AddCategoryBudgetScreenState extends State<AddCategoryBudgetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _maxAmountController = TextEditingController();

  CategoryResponse? _selectedCategory;
  CurrencyTypeResponse? _selectedCurrency;
  PeriodTypeResponse? _selectedPeriod;

  List<CategoryResponse> _categories = [];
  List<CurrencyTypeResponse> _currencies = [];
  List<PeriodTypeResponse> _periodTypes = [];

  final _categoryBudgetService = CategoryBudgetService();
  final _categoryService = CategoryService();
  final _currencyTypeService = CurrencyTypeService();
  final _periodTypeService = PeriodTypeService();

  @override
  void initState() {
    super.initState();
    _loadDropdowns();
  }

  Future<void> _loadDropdowns() async {
    try {
      final categories = await _categoryService.getAllCategories();
      final currencies = await _currencyTypeService.getAllCurrencyTypes();
      final periods = await _periodTypeService.getAllPeriodTypes();

      setState(() {
        _categories = categories;
        _currencies = currencies;
        _periodTypes = periods;
      });
    } catch (e) {
      print('Error loading dropdown data: $e');
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() &&
        _selectedCategory != null &&
        _selectedCurrency != null &&
        _selectedPeriod != null) {
      final request = CategoryBudgetRequest(
        categoryId: _selectedCategory!.id,
        currencyTypeId: _selectedCurrency!.id,
        periodTypeId: _selectedPeriod!.id,
        maxAmount: double.parse(_maxAmountController.text),
      );

      final response = await _categoryBudgetService.createCategoryBudget(request);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response != null ? 'Budget added successfully' : 'Failed to add budget',
          ),
          backgroundColor: response != null ? Colors.green : Colors.red,
        ),
      );

      if (response != null) {
        Navigator.pop(context, response);
      }
    }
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

  Widget _buildDropdownFormField<T>({
    required T? selectedValue,
    required List<T> items,
    required String label,
    required ValueChanged<T?> onChanged,
    required String Function(T) displayName,
  }) {
    return DropdownButtonFormField<T>(
      value: selectedValue,
      decoration: _inputDecoration(label),
      items: items
          .map((item) => DropdownMenuItem<T>(
                value: item,
                child: Text(displayName(item)),
              ))
          .toList(),
      onChanged: onChanged,
      dropdownColor: Colors.blue.shade50,
      validator: (value) => value == null ? 'Choose a $label' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text('Add Category Budget'),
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
              TextFormField(
                controller: _maxAmountController,
                decoration: _inputDecoration('Max Amount'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) => value == null || value.isEmpty ? 'Enter an amount' : null,
              ),
              SizedBox(height: 16),
              _buildDropdownFormField<CategoryResponse>(
                selectedValue: _selectedCategory,
                items: _categories,
                label: 'Category',
                onChanged: (val) => setState(() => _selectedCategory = val),
                displayName: (category) => category.name,
              ),
              SizedBox(height: 16),
              _buildDropdownFormField<CurrencyTypeResponse>(
                selectedValue: _selectedCurrency,
                items: _currencies,
                label: 'Currency',
                onChanged: (val) => setState(() => _selectedCurrency = val),
                displayName: (currency) => currency.name,
              ),
              SizedBox(height: 16),
              _buildDropdownFormField<PeriodTypeResponse>(
                selectedValue: _selectedPeriod,
                items: _periodTypes,
                label: 'Period',
                onChanged: (val) => setState(() => _selectedPeriod = val),
                displayName: (period) => period.name,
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
                  ),
                  child: Text('Add Budget'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
