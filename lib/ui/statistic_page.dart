import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

import '../river_states/local_sum_provider.dart';
import '../models/model_transaction.dart';

class StatisticPage extends StatelessWidget {
  const StatisticPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<LocalSumProvider>();

    final box = Hive.box<ModelTransaction>('history');
    final transactions = box.values.toList();

    List<FlSpot> incomeSpots = [];
    List<FlSpot> outcomeSpots = [];
    List<FlSpot> balanceSpots = [];

    double runningBalance = 0;
    DateTime thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    for (var tx in transactions) {
      if (tx.date.isBefore(thirtyDaysAgo)) {
        runningBalance += (tx.type == 'income' ? tx.amount : -tx.amount);
      }
    }

    for (int i = 30; i >= 0; i--) {
      DateTime date = DateTime.now().subtract(Duration(days: i));
      double dayIncome = 0;
      double dayOutcome = 0;
      
      for (var tx in transactions) {
        if (tx.date.day == date.day &&
            tx.date.month == date.month &&
            tx.date.year == date.year) {
          if (tx.type == 'income') {
            dayIncome += tx.amount;
          } else if (tx.type == 'outcome') {
            dayOutcome += tx.amount;
          }
        }
      }

      runningBalance += (dayIncome - dayOutcome);
      double x = (30 - i).toDouble();
      
      incomeSpots.add(FlSpot(x, dayIncome));
      outcomeSpots.add(FlSpot(x, dayOutcome));
      balanceSpots.add(FlSpot(x, runningBalance));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F9),
      appBar: AppBar(
        title: const Text("Аналитика"),
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader("ДВИЖЕНИЕ СРЕДСТВ"),
            const SizedBox(height: 16),
            _buildChartCard(
              title: "Доходы и расходы за 30 дней",
              chart: LineChart(
                _baseChartData([
                  _lineData(incomeSpots, const Color(0xFF10B981)), // Emerald Green
                  _lineData(outcomeSpots, const Color(0xFFE11D48)), // Rose Red
                ]),
              ),
              legend: _buildLegend([
                _legendItem("Доходы", const Color(0xFF10B981)),
                _legendItem("Расходы", const Color(0xFFE11D48)),
              ]),
            ),
            const SizedBox(height: 32),
            _buildSectionHeader("ДИНАМИКА БАЛАНСА"),
            const SizedBox(height: 16),
            _buildChartCard(
              title: "История баланса",
              chart: LineChart(
                _baseChartData([
                  _lineData(balanceSpots, const Color(0xFFE11D48), isBold: true), // Crimson
                ]),
              ),
              legend: _buildLegend([
                _legendItem("Текущий баланс", const Color(0xFFE11D48)),
              ]),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        color: const Color(0xFF2E1A1C).withOpacity(0.4),
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildChartCard({required String title, required Widget chart, required Widget legend}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F1F1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: Color(0xFF2E1A1C),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 240,
            child: chart,
          ),
          const SizedBox(height: 24),
          legend,
        ],
      ),
    );
  }

  LineChartData _baseChartData(List<LineChartBarData> lines) {
    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        drawHorizontalLine: true,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: Colors.grey.withOpacity(0.08),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 54,
            interval: _calculateInterval(lines),
            getTitlesWidget: (value, meta) {
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  _formatYAxis(value),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF2E1A1C).withOpacity(0.4),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: lines,
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((barSpot) {
              final flSpot = barSpot;
              return LineTooltipItem(
                "${flSpot.y.toStringAsFixed(1)} KGS",
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              );
            }).toList();
          },
        ),
      ),
    );
  }

  LineChartBarData _lineData(List<FlSpot> spots, Color color, {bool isBold = false}) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: isBold ? 4 : 3,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withOpacity(0.12),
            color.withOpacity(0.0),
          ],
        ),
      ),
    );
  }

  double _calculateInterval(List<LineChartBarData> lines) {
    double maxY = 0;
    for (var line in lines) {
      for (var spot in line.spots) {
        if (spot.y.abs() > maxY) maxY = spot.y.abs();
      }
    }
    return maxY > 0 ? (maxY / 4) : 1.0;
  }

  String _formatYAxis(double value) {
    if (value.abs() >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value.abs() >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toInt().toString();
  }

  Widget _buildLegend(List<Widget> items) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: items,
    );
  }

  Widget _legendItem(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF2E1A1C),
            ),
          ),
        ],
      ),
    );
  }
}
