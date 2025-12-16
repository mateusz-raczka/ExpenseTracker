import 'package:flutter/material.dart';
import '../models/responses/category_budget_response.dart';
import '../services/category_budget_service.dart';
import '../widgets/base_layout.dart';
import 'add_category_budget_screen.dart';

class CategoryBudgetScreen extends StatefulWidget {
  @override
  _CategoryBudgetScreenState createState() => _CategoryBudgetScreenState();
}

class _CategoryBudgetScreenState extends State<CategoryBudgetScreen> {
  final CategoryBudgetService _categoryBudgetService = CategoryBudgetService();
  List<CategoryBudgetResponse> budgets = [];
  late Future<void> _fetchBudgetsFuture;

  @override
  void initState() {
    super.initState();
    _fetchBudgetsFuture = fetchBudgets();
  }

  Future<void> fetchBudgets() async {
    try {
      final fetchedBudgets = await _categoryBudgetService.getAllCategoryBudgets(orderBy: "category");
      setState(() {
        budgets = fetchedBudgets;
      });
    } catch (e) {
      print("Error loading budgets: $e");
    }
  }

  Widget _buildBudgetCard(CategoryBudgetResponse budget) {
    final progress = budget.amount / budget.maxAmount;
    final percentLeft = ((1 - progress) * 100).clamp(0, 100).toStringAsFixed(0);
    final periodTypeName = budget.periodType.name;

    Color _getProgressColor(double percent) {
      if (percent >= 70) return Colors.green;
      if (percent >= 30) return Colors.orange;
      return Colors.redAccent;
    }

    final progressColor = _getProgressColor((1 - progress) * 100);

    return Card(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  budget.category.name,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  periodTypeName,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    backgroundColor: Colors.grey.shade300,
                    color: progressColor,
                    minHeight: 10,
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  '$percentLeft%',
                  style: TextStyle(
                    fontSize: 14,
                    color: progressColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              '${budget.amount.toStringAsFixed(2)} / ${budget.maxAmount.toStringAsFixed(2)} ${budget.currencyType.name}',
              style: TextStyle(
                fontSize: 14,
                color: progress > 1.0 ? Colors.redAccent : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBudgetList() {
    return ListView.builder(
      itemCount: budgets.length,
      itemBuilder: (context, index) {
        return _buildBudgetCard(budgets[index]);
      },
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddCategoryBudgetScreen()),
        );
        setState(() {
          _fetchBudgetsFuture = fetchBudgets();
        });
      },
      backgroundColor: Colors.blue.shade400,
      foregroundColor: Colors.white,
      child: Icon(Icons.add, size: 30),
    );
  }

  Widget _buildNoCategoryBudgets() {
    return Center(
      child: Text(
        'No category budgets available',
        style: TextStyle(fontSize: 16, color: Colors.grey),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      title: 'Category Budgets',
      floatingActionButton: _buildFloatingActionButton(),
      child: FutureBuilder(
        future: _fetchBudgetsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (budgets.isEmpty) {
            return _buildNoCategoryBudgets();
          }
          return _buildBudgetList();
        },
      ),
    );
  }
}