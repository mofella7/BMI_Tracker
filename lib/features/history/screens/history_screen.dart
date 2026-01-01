import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../providers/index_controller.dart';
import '../../../../core/models/bmi_entry.dart';
import '../../../../core/constants/colors.dart';
import '../../calculator/screens/result_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.grey[400] : Colors.grey;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('History', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          Consumer<BmiController>(
            builder: (context, controller, child) {
              if (controller.history.isEmpty) return const SizedBox();
              return IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.grey),
                onPressed: () => _showClearHistoryDialog(context, controller),
              );
            },
          ),
        ],
      ),
      body: Consumer<BmiController>(
        builder: (context, controller, child) {
          if (controller.history.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.history, size: 80, color: Colors.grey[300]),
                   const SizedBox(height: 16),
                   Text(
                    'No history yet',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey[400]),
                   ),
                   const SizedBox(height: 8),
                   const Text(
                    'Calculate your BMI to see it here',
                     style: TextStyle(color: Colors.grey),
                   ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: controller.history.length,
            itemBuilder: (context, index) {
              final entry = controller.history[index];
              return Dismissible(
                key: Key(entry.id),
                direction: DismissDirection.horizontal,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                secondaryBackground: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) {
                  controller.deleteEntry(entry.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('Entry deleted'),
                      behavior: SnackBarBehavior.floating,
                      action: SnackBarAction(
                        label: 'Undo',
                        onPressed: () {
                          controller.insertEntryAt(index, entry);
                        },
                      ),
                    ),
                  );
                },
                child: _HistoryCard(entry: entry, theme: theme, textColor: textColor, subTextColor: subTextColor ?? Colors.grey),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showClearHistoryDialog(BuildContext context, BmiController controller) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to delete all history? This action cannot be undone.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              controller.clearHistory();
              Navigator.pop(context);
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final BmiEntry entry;
  final ThemeData theme;
  final Color textColor;
  final Color subTextColor;
  
  const _HistoryCard({
    required this.entry,
    required this.theme,
    required this.textColor,
    required this.subTextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ResultScreen(entry: entry)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(
                  entry.bmi.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                SizedBox(
                  width: 140, // Constrain width for long text
                  child: Text(
                    entry.category,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14, 
                      color: _getColorForCategory(entry.category, entry.age), 
                      fontWeight: FontWeight.w500
                    ),
                  ),
                ),
                  ],
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      DateFormat.MMMd().format(entry.createdAt),
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: textColor),
                    ),
                    Text(
                      DateFormat.jm().format(entry.createdAt),
                      style: TextStyle(fontSize: 12, color: subTextColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${entry.weightKg.toInt()}kg / ${entry.heightCm.toInt()}cm',
                      style: TextStyle(fontSize: 12, color: subTextColor),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: Colors.grey[300]),
              ],
            ),
          ),
        ),
      ),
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
