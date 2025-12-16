import 'package:flutter/material.dart';
import 'package:flutter_application/screens/upload_receipt_screen.dart';
import 'package:intl/intl.dart';
import 'package:flutter_application/models/responses/transaction_response.dart';
import 'package:flutter_application/services/transaction_service.dart';
import 'package:flutter_application/utils/icon_mapper.dart';
import 'package:flutter_application/screens/add_transaction_screen.dart';
import '../widgets/base_layout.dart';
import 'package:flutter_application/services/category_service.dart';
import 'package:flutter_application/services/transaction_method_service.dart';
import 'package:flutter_application/models/responses/category_response.dart';
import 'package:flutter_application/models/responses/transaction_method_response.dart';

class TransactionsScreen extends StatefulWidget {
  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final _transactionService = TransactionService();
  final _categoryService = CategoryService();
  final _transactionMethodService = TransactionMethodService();
  final _scrollController = ScrollController();

  final List<TransactionResponse> _transactions = [];
  final Map<String, List<TransactionResponse>> _groupedTransactions = {};
  List<CategoryResponse> _categories = [];
  List<TransactionMethodResponse> _transactionMethods = [];
  late Future<void> _initialFetch;

  int _pageNumber = 1;
  bool _isLoading = false;
  bool _showFilters = false;
  bool _filtersChanged = false;

  bool? _filterIsExpense;
  String? _filterMethod;
  String? _filterCategoryId;
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;

  @override
  void initState() {
    super.initState();
    _initialFetch = _fetchInitialData();
    _scrollController.addListener(_onScroll);
  }

  Future<void> _fetchInitialData() async {
    try {
      final categories = await _categoryService.getAllCategories();
      final methods =
          await _transactionMethodService.getAllTransactionMethods();

      setState(() {
        _categories = categories;
        _transactionMethods = methods;
      });

      await _fetchTransactions();
    } catch (e) {
      debugPrint('Error fetching categories or methods: $e');
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchTransactions({bool reset = false}) async {
    if (_isLoading) return;

    if (reset) {
      setState(() {
        _pageNumber = 1;
        _transactions.clear();
        _groupedTransactions.clear();
      });
    }

    setState(() => _isLoading = true);

    try {
      final filter = _buildFilterQuery();
      final newTransactions = await _transactionService.getAllTransactions(
        descending: true,
        orderBy: "date",
        pageNumber: _pageNumber,
        pageSize: 15,
        filter: filter,
      );

      setState(() {
        _transactions.addAll(newTransactions);
        _groupTransactionsByDate();
        _isLoading = false;
        if (newTransactions.isNotEmpty) _pageNumber++;
      });
    } catch (e) {
      debugPrint('Error fetching transactions: $e');
      setState(() => _isLoading = false);
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _fetchTransactions();
    }
  }

  void _groupTransactionsByDate() {
    _groupedTransactions.clear();
    for (var tx in _transactions) {
      final dateKey = DateFormat('MM/dd/yyyy').format(tx.createdDate);
      _groupedTransactions.putIfAbsent(dateKey, () => []).add(tx);
    }
  }

  String? _buildFilterQuery() {
    final filters = <String>[];

    if (_filterIsExpense != null) filters.add('isExpense:${_filterIsExpense!}');
    if (_filterMethod != null)
      filters.add('transactionMethodId:$_filterMethod');
    if (_filterCategoryId != null) filters.add('categoryId:$_filterCategoryId');

    if (_filterStartDate != null) {
      final start = DateFormat('yyyy-MM-dd').format(_filterStartDate!);
      filters.add('startDate:$start');
    }
    if (_filterEndDate != null) {
      final end = DateFormat('yyyy-MM-dd').format(_filterEndDate!);
      filters.add('endDate:$end');
    }

    return filters.isEmpty ? null : filters.join(',');
  }

  Future<void> _navigateToAddTransaction(bool isExpense) async {
    final newTransaction = await Navigator.push<TransactionResponse?>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(isExpense: isExpense),
      ),
    );

    if (newTransaction != null) {
      setState(() {
        _transactions.insert(0, newTransaction);
        _groupTransactionsByDate();
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final initialDate =
        isStart
            ? (_filterStartDate ?? DateTime.now())
            : (_filterEndDate ?? DateTime.now());
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        if (isStart) {
          _filterStartDate = pickedDate;
          if (_filterEndDate != null && _filterEndDate!.isBefore(pickedDate)) {
            _filterEndDate = pickedDate;
          }
        } else {
          _filterEndDate = pickedDate;
          if (_filterStartDate != null &&
              _filterStartDate!.isAfter(pickedDate)) {
            _filterStartDate = pickedDate;
          }
        }
        _filtersChanged = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      title: 'Expense Tracker',
      child: FutureBuilder<void>(
        future: _initialFetch,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFiltersSection(),
              Expanded(
                child:
                    _groupedTransactions.isEmpty
                        ? _buildEmptyState()
                        : _buildGroupedTransactionList(),
              ),
              _buildAddTransactionButtons(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() => Center(
    child: Text(
      'No transactions yet.',
      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
    ),
  );

  Widget _buildGroupedTransactionList() {
    final dates = _groupedTransactions.keys.toList();

    return ListView.builder(
      controller: _scrollController,
      itemCount: dates.length + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == dates.length) {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final date = dates[index];
        final transactionsForDate = _groupedTransactions[date]!;

        return _buildTransactionGroup(date, transactionsForDate);
      },
    );
  }

  Widget _buildTransactionGroup(
    String date,
    List<TransactionResponse> transactions,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDateHeader(date),
        ...transactions.map(_buildTransactionCard),
      ],
    );
  }

  Widget _buildDateHeader(String date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          date,
          style: const TextStyle(fontSize: 20, color: Colors.black),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(TransactionResponse tx) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        leading: _buildCategoryIcon(getCategoryIcon(tx.category?.iconId, 30)),
        title: Text(
          '${tx.isExpense ? '-' : '+'}${tx.value.toStringAsFixed(2)} ${tx.currencyType.name}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: tx.isExpense ? Colors.redAccent : Colors.green,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Text(
            tx.category?.name ?? 'Income',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
        ),
        trailing: _buildTransactionInfo(tx),
      ),
    );
  }

  Widget _buildCategoryIcon(Icon icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border.all(color: Colors.grey.shade300, width: 2),
        shape: BoxShape.circle,
      ),
      child: icon,
    );
  }

  Widget _buildTransactionInfo(TransactionResponse tx) {
    final formattedDate = DateFormat('MM/dd/yyyy HH:mm').format(tx.createdDate);
    final methodIcon = getTransactionMethodIcon(tx.transactionMethod.name, 26);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          formattedDate,
          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            methodIcon,
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                tx.transactionMethod.name,
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAddTransactionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildAddButton('Add Income', false, Colors.blue.shade400),
            flex: 2,
          ),
          const SizedBox(width: 16),
          Expanded(child: _buildUploadReceiptButton()),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: _buildAddButton(
              'Add Expense',
              true,
              Colors.white,
              outline: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadReceiptButton() {
    return IconButton(
      onPressed: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => UploadReceiptScreen()),
        );
        if (result != null) {
          _fetchTransactions(reset: true);
        }
      },
      icon: Icon(Icons.upload_file, size: 30, color: Colors.blue.shade400),
    );
  }

  Widget _buildAddButton(
    String label,
    bool isExpense,
    Color color, {
    bool outline = false,
  }) {
    final style =
        outline
            ? OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.blue.shade400),
              foregroundColor: Colors.blue.shade400,
              backgroundColor: color,
            )
            : ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
            );

    return outline
        ? OutlinedButton(
          onPressed: () => _navigateToAddTransaction(isExpense),
          style: style,
          child: Text(label),
        )
        : ElevatedButton(
          onPressed: () => _navigateToAddTransaction(isExpense),
          style: style,
          child: Text(label),
        );
  }

  Widget _buildFiltersSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.blueAccent)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            _buildFilterToggle(),
            if (_showFilters) _buildFilterWidgets(),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterToggle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const Text(
          'Filters',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: Icon(
            _showFilters ? Icons.expand_less : Icons.expand_more,
            color: Colors.blueAccent,
            size: 36,
          ),
          onPressed: () => setState(() => _showFilters = !_showFilters),
        ),
      ],
    );
  }

  Widget _buildFilterWidgets() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),

        // Transaction Type Filter
        Text(
          "Transaction Type",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Wrap(
          spacing: 8,
          children: [
            _buildFilterChip('All', _filterIsExpense == null, () {
              _toggleFilter(() => _filterIsExpense = null);
            }),
            _buildFilterChip('Expense', _filterIsExpense == true, () {
              _toggleFilter(() => _filterIsExpense = true);
            }),
            _buildFilterChip('Income', _filterIsExpense == false, () {
              _toggleFilter(() => _filterIsExpense = false);
            }),
          ],
        ),

        const SizedBox(height: 16),

        // Transaction Method Filter
        Text(
          "Transaction Method",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: Text('All'),
                selected: _filterMethod == null,
                onSelected: (v) => _toggleFilter(() => _filterMethod = null),
              ),
              const SizedBox(width: 8),
              ..._transactionMethods.map((method) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(method.name),
                    selected: _filterMethod == method.id,
                    onSelected:
                        (v) => _toggleFilter(
                          () => _filterMethod = v ? method.id : null,
                        ),
                  ),
                );
              }).toList(),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // Date Range Filter
        Text(
          "Date Range",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Row(
          children: [
            _buildDatePickerButton(
              label:
                  _filterStartDate != null
                      ? DateFormat.yMd().format(_filterStartDate!)
                      : 'Start Date',
              onPressed: () => _selectDate(context, true),
            ),
            const SizedBox(width: 16),
            _buildDatePickerButton(
              label:
                  _filterEndDate != null
                      ? DateFormat.yMd().format(_filterEndDate!)
                      : 'End Date',
              onPressed: () => _selectDate(context, false),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Category Filter
        Text(
          "Category",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        DropdownButton<String?>(
          isExpanded: true,
          value: _filterCategoryId,
          hint: const Text('All Categories'),
          items: [
            const DropdownMenuItem(value: null, child: Text('All Categories')),
            ..._categories.map((category) {
              return DropdownMenuItem(
                value: category.id,
                child: Text(category.name),
              );
            }).toList(),
          ],
          onChanged:
              (val) => setState(() {
                _filterCategoryId = val;
                _filtersChanged = true;
              }),
        ),

        const SizedBox(height: 16),

        // Apply / Clear Buttons
        Row(
          children: [
            ElevatedButton(
              onPressed: _filtersChanged ? _applyFilters : null,
              child: const Text('Apply Filters'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
              ),
            ),
            const SizedBox(width: 16),
            OutlinedButton(
              onPressed: _clearFilters,
              child: const Text('Clear Filters'),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.redAccent),
                foregroundColor: Colors.redAccent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterChip(
    String label,
    bool selected,
    VoidCallback onSelected,
  ) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: Colors.blue.shade200,
    );
  }

  Widget _buildDatePickerButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton(onPressed: onPressed, child: Text(label));
  }

  void _toggleFilter(VoidCallback change) {
    setState(() {
      change();
      _filtersChanged = true;
    });
  }

  void _applyFilters() {
    setState(() {
      _showFilters = false;
      _filtersChanged = false;
    });
    _fetchTransactions(reset: true);
  }

  void _clearFilters() {
    setState(() {
      _filterIsExpense = null;
      _filterMethod = null;
      _filterCategoryId = null;
      _filterStartDate = null;
      _filterEndDate = null;
      _filtersChanged = true;
    });
  }
}
