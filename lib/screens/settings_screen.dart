import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/responses/currency_type_response.dart';
import '../models/requests/settings_update_request.dart';
import '../services/currency_type_service.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<CurrencyTypeResponse> _currencies = [];
  CurrencyTypeResponse? _selectedCurrency;

  final _currencyTypeService = CurrencyTypeService();
  final _settingsService = SettingsService();

  @override
  void initState() {
    super.initState();
    _loadCurrencies();
  }

  Future<void> _loadCurrencies() async {
    try {
      final currencies = await _currencyTypeService.getAllCurrencyTypes();
      final prefs = await SharedPreferences.getInstance();
      final savedCurrencyId = prefs.getString('currencyId');

      CurrencyTypeResponse? selected;
      if (savedCurrencyId != null) {
        selected = currencies.firstWhere(
          (c) => c.id == savedCurrencyId,
          orElse: () => currencies.first,
        );
      }

      setState(() {
        _currencies = currencies;
        _selectedCurrency = selected ?? (currencies.isNotEmpty ? currencies.first : null);
      });
    } catch (e) {
      print('Error loading currencies: $e');
    }
  }

  Future<void> _saveCurrency(CurrencyTypeResponse? currency) async {
    if (currency == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currencyId', currency.id);
    final savedSettingsId = prefs.getString('settingsId');

    try {
      final success = await _settingsService.updateSettings(
        SettingsUpdateRequest(currencyTypeId: currency.id),
        savedSettingsId ?? '',
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Currency saved'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update backend settings'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error updating backend settings: $e');
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text('Settings'),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<CurrencyTypeResponse>(
              value: _selectedCurrency,
              decoration: _inputDecoration('Currency'),
              items: _currencies
                  .map((currency) => DropdownMenuItem(
                        value: currency,
                        child: Text(currency.name),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCurrency = value;
                });
                _saveCurrency(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}