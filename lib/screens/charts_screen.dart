import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application/models/responses/chart_data_response.dart';
import 'package:flutter_application/models/responses/chart_column_data_response.dart';
import 'package:flutter_application/services/chart_data_service.dart';
import 'package:flutter_application/services/report_service.dart';
import '../widgets/base_layout.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChartsScreen extends StatefulWidget {
  const ChartsScreen({Key? key}) : super(key: key);

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  final ChartService _chartService = ChartService();
  final ReportService _reportService = ReportService();
  final double width = 16;

  late List<BarChartGroupData> rawBarGroups;
  late List<BarChartGroupData> showingBarGroups;

  List<String> labels = [];
  int touchedGroupIndex = -1;
  String _selectedPeriod = 'Monthly';
  late Future<ChartDataResponse?> _futureData;

  final Color expenseBarColor = Colors.redAccent;
  final Color incomeBarColor = Colors.green;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedCurrencyId = prefs.getString('currencyId') ?? "";

    setState(() {
      _futureData = _chartService.getChartData(
        _selectedPeriod.toLowerCase(),
        savedCurrencyId,
      );
    });
  }

  void _reload(String period) async {
    final prefs = await SharedPreferences.getInstance();
    final savedCurrencyId = prefs.getString('currencyId') ?? "";

    setState(() {
      _selectedPeriod = period;
      _futureData = _chartService.getChartData(
        period.toLowerCase(),
        savedCurrencyId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseLayout(
      title: 'Charts',
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildTopRow(),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<ChartDataResponse?>(
                future: _futureData,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final data = snapshot.data!.data;
                  labels = data.map((e) => e.column).toList();

                  rawBarGroups = data.asMap().entries.map((entry) {
                    return makeGroupData(
                      entry.key,
                      entry.value.totalIncomes,
                      entry.value.totalExpenses,
                    );
                  }).toList();

                  showingBarGroups = List.of(rawBarGroups);

                  return BarChart(
                    BarChartData(
                      maxY: _getMaxY(data),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipColor: (_) => Colors.blueGrey.shade300,
                          maxContentWidth: 200,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final label = rodIndex == 0 ? 'Income' : 'Expense';
                            return BarTooltipItem(
                              '$label: ${rod.toY.toStringAsFixed(2)}',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            );
                          },
                        ),
                        touchCallback: (event, response) {
                          if (response == null ||
                              response.spot == null ||
                              !event.isInterestedForInteractions) {
                            setState(() => touchedGroupIndex = -1);
                            return;
                          }
                          setState(() {
                            touchedGroupIndex =
                                response.spot!.touchedBarGroupIndex;
                          });
                        },
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: _getMaxY(data) / 3,
                            reservedSize: 60,
                            getTitlesWidget: _buildRightTitle,
                          ),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: _buildBottomTitle,
                            reservedSize: 42,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: showingBarGroups,
                      gridData: FlGridData(
                        show: true,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: Colors.grey.shade400,
                          strokeWidth: 1,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ElevatedButton.icon(
          onPressed: () async {
            final data = await _futureData;
            if (data != null) {
              await _reportService.downloadChartReport(data);
            }
          },
          icon: const Icon(Icons.download),
          label: const Text("Download"),
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.blue.shade500,
          ),
        ),
        Row(
          children: [
            Text(
              _selectedPeriod,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            PopupMenuButton<String>(
              onSelected: _reload,
              icon: Icon(Icons.filter_list, color: Colors.blue.shade400, size: 36),
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'Weekly', child: Text('Weekly')),
                const PopupMenuItem(value: 'Monthly', child: Text('Monthly')),
                const PopupMenuItem(value: 'Quarterly', child: Text('Quarterly')),
                const PopupMenuItem(value: 'Semiannually', child: Text('Semiannually')),
                const PopupMenuItem(value: 'Yearly', child: Text('Yearly')),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRightTitle(double value, TitleMeta meta) {
    final style = const TextStyle(
      color: Colors.black,
      fontWeight: FontWeight.w600,
      fontSize: 12,
    );

    String label;
    if (value == 0) {
      label = '0';
    } else if (value >= 1000000000000) {
      label = '${(value / 1000000000000).toStringAsFixed(1)}B';
    } else if (value >= 1000000) {
      label = '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      label = '${(value / 1000).toStringAsFixed(1)}K';
    } else {
      label = value.toStringAsFixed(0);
    }

    return SideTitleWidget(meta: meta, child: Text(label, style: style));
  }

  Widget _buildBottomTitle(double value, TitleMeta meta) {
    final style = const TextStyle(
      color: Colors.black,
      fontWeight: FontWeight.w600,
      fontSize: 12,
    );

    final index = value.toInt();
    final text = index >= 0 && index < labels.length ? labels[index] : '';

    return SideTitleWidget(
      meta: meta,
      space: 12,
      child: Text(text, style: style),
    );
  }

  BarChartGroupData makeGroupData(int x, double y1, double y2) {
    return BarChartGroupData(
      barsSpace: 6,
      x: x,
      barRods: [
        BarChartRodData(toY: y1, color: incomeBarColor, width: width),
        BarChartRodData(toY: y2, color: expenseBarColor, width: width),
      ],
    );
  }

  double _getMaxY(List<ChartColumnDataResponse> data) {
    final maxIncome = data
        .map((e) => e.totalIncomes)
        .fold(0.0, (a, b) => a > b ? a : b);
    final maxExpense = data
        .map((e) => e.totalExpenses)
        .fold(0.0, (a, b) => a > b ? a : b);
    return (1.2 * (maxIncome > maxExpense ? maxIncome : maxExpense))
        .ceilToDouble();
  }
}