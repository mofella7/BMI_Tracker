import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/models/bmi_entry.dart';
import '../../../../providers/index_controller.dart';

class TrendsScreen extends StatelessWidget {
  const TrendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final primary = AppColors.primary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('BMI Trends', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Consumer<BmiController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.history.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.show_chart, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text("No data to show", style: TextStyle(color: Colors.grey[600], fontSize: 18)),
                ],
              ),
            );
          }

          // Sort entries by date ascending for the chart
          final sortedHistory = List<BmiEntry>.from(controller.history)
            ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

          // Prepare spots
          final spots = sortedHistory.asMap().entries.map((e) {
            return FlSpot(e.key.toDouble(), e.value.bmi);
          }).toList();

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppColors.softShadow,
                  ),
                  padding: const EdgeInsets.only(right: 24, left: 12, top: 24, bottom: 12),
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 5,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: Colors.grey.withAlpha(50),
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index >= 0 && index < sortedHistory.length) {
                                // Show date for first, last, and some in between to avoid crowding
                                // Simple logic: Show if index % (total/4) == 0 ?
                                // Or purely index based. Let's just show minimal first/last/middle for now
                                // or every Nth element if list is long.
                                if (sortedHistory.length > 5 && index % (sortedHistory.length ~/ 4 + 1) != 0) {
                                   return const SizedBox.shrink();
                                }
                                
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(
                                    DateFormat('MM/dd').format(sortedHistory[index].createdAt),
                                    style: TextStyle(color: Colors.grey[600], fontSize: 10),
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 5,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: TextStyle(color: Colors.grey[600], fontSize: 12),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      minX: 0,
                      maxX: (sortedHistory.length - 1).toDouble(),
                      minY: 10, // Reasonable BMI min
                      maxY: 45, // Reasonable BMI max
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: primary,
                          barWidth: 4,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: primary.withAlpha(50),
                          ),
                        ),
                      ],
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots.map((LineBarSpot touchedSpot) {
                              final textStyle = TextStyle(
                                color: isDark ? Colors.black : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              );
                              return LineTooltipItem(
                                '${touchedSpot.y.toStringAsFixed(1)} BMI',
                                textStyle,
                              );
                            }).toList();
                          },
                          getTooltipColor: (_) => primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Optional Stats below chart
                if (sortedHistory.isNotEmpty) ...[
                   _buildStatRow(theme, "Start", sortedHistory.first.bmi, textColor),
                   const SizedBox(height: 12),
                   _buildStatRow(theme, "Current", sortedHistory.last.bmi, textColor),
                   const SizedBox(height: 12),
                   _buildStatRow(theme, "Total Entries", sortedHistory.length.toDouble(), textColor, isInt: true),
                ]
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatRow(ThemeData theme, String label, double value, Color textColor, {bool isInt = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
         color: theme.cardColor,
         borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: Colors.grey)),
          Text(
            isInt ? value.toInt().toString() : value.toStringAsFixed(1),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
          ),
        ],
      ),
    );
  }
}
