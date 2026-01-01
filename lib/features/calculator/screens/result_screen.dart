import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/models/bmi_entry.dart';

class ResultScreen extends StatelessWidget {
  final BmiEntry entry;

  const ResultScreen({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.grey[400] : Colors.grey;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Your Result', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Your Body Mass Index',
                style: TextStyle(fontSize: 18, color: subTextColor, letterSpacing: 1.2),
              ),
              const SizedBox(height: 24),
              
              // Result Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32.0),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: AppColors.softShadow,
                ),
                child: Column(
                  children: [
                    Text(
                      entry.bmi.toStringAsFixed(1),
                      style: const TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const SizedBox(height: 10),
                    if (entry.age < 20) ...[
                      Text(
                        "Result shown",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        entry.category, // Disclaimer message
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: subTextColor,
                          height: 1.3,
                        ),
                      ),
                    ] else ...[
                      Text(
                        entry.category,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: _getColorForCategory(entry.category, entry.age),
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                    
                    // Gauge Bar - Always shown now
                    _buildGaugeBar(entry.bmi),
                    const SizedBox(height: 32),
                    
                    // Info Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildInfoItem('Weight', '${entry.weightKg}kg', textColor, subTextColor ?? Colors.grey),
                        _buildInfoItem('Height', '${entry.heightCm.round()}cm', textColor, subTextColor ?? Colors.grey),
                        _buildInfoItem('Age', '${entry.age}', textColor, subTextColor ?? Colors.grey),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 48),
              
              Text(
                'Measured on ${DateFormat.yMMMd().format(entry.createdAt)} at ${DateFormat.jm().format(entry.createdAt)}',
                style: TextStyle(color: subTextColor, fontSize: 13),
              ),
              

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, Color textColor, Color subTextColor) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: subTextColor, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
      ],
    );
  }

  Widget _buildGaugeBar(double bmi) {
    // Range typically 15 to 40
    // Underweight < 18.5 (Blue)
    // Normal 18.5 - 25 (Green)
    // Overweight 25 - 30 (Orange)
    // Obese > 30 (Red)
    
    // Calculate position 0.0 to 1.0
    double normalizedBmi = (bmi - 15) / (40 - 15);
    if (normalizedBmi < 0) normalizedBmi = 0;
    if (normalizedBmi > 1) normalizedBmi = 1;

    return Column(
      children: [
        SizedBox(
          height: 12,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                Expanded(flex: 35, child: Container(color: Colors.blue[300])), // ~18.5
                Expanded(flex: 65, child: Container(color: Colors.green[400])), // ~25
                Expanded(flex: 50, child: Container(color: Colors.orange[400])), // ~30
                Expanded(flex: 100, child: Container(color: Colors.red[400])), // 40+
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment(normalizedBmi * 2 - 1, 0), // alignment x is -1 to 1
          child: Column(
            children: [
              Icon(Icons.arrow_drop_up, color: _getColorForCategory(entry.category, entry.age), size: 30),
            ],
          ),
        ),
      ],
    );
  }

  Color _getColorForCategory(String category, int age) {
    if (age < 20) return Colors.grey;
    if (category.contains('Underweight')) return Colors.blue;
    if (category.contains('Normal')) return Colors.green;
    if (category.contains('Overweight')) return Colors.orange;
    if (category.contains('Obese')) return Colors.red;
    return AppColors.primary;
  }
}
