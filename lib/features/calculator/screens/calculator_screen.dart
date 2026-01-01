import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/colors.dart';
import '../../../../providers/index_controller.dart';
import '../../../../providers/auth_controller.dart';
import 'result_screen.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  double _weightKg = 70;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subTextColor = isDark ? Colors.grey[400] : Colors.grey;

    final user = Provider.of<AuthController>(context).currentUserModel;

    if (user == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Indexly', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)), 
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting & Profile Info
                  Text(
                    'Hello, ${user.name}', 
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor)
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${user.sex.toUpperCase()}  •  ${user.age} Years  •  ${user.heightCm.toInt()} cm',
                    style: TextStyle(fontSize: 16, color: subTextColor, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 30),

                  // Weight Card
                  Center(
                    child: _buildCounterCard(
                      'Weight (kg)',
                      _weightKg,
                      (val) => setState(() => _weightKg = val),
                      theme,
                      textColor,
                      subTextColor,
                      isDouble: true,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Calculate Button
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Container(
              width: double.infinity,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withAlpha(100),
                    blurRadius: 15,
                    offset: const Offset(0, 5)
                  )
                ],
              ),
              child: ElevatedButton(
                onPressed: _calculateAndNavigate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('Calculate BMI', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCounterCard(String title, double value, Function(double) onChanged, ThemeData theme, Color textColor, Color? subTextColor, {bool isDouble = false}) {
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softShadow,
      ),
      padding: const EdgeInsets.all(30.0),
      child: Column(
        children: [
          Text(title, style: TextStyle(color: subTextColor, fontSize: 18)),
          const SizedBox(height: 10),
          Text(
            isDouble ? value.toStringAsFixed(1) : value.toInt().toString(),
            style: TextStyle(fontSize: 50, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRoundBtn(Icons.remove, () => onChanged(value - 1), theme.brightness),
              const SizedBox(width: 30),
              _buildRoundBtn(Icons.add, () => onChanged(value + 1), theme.brightness),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoundBtn(IconData icon, VoidCallback onPressed, Brightness brightness) {
    return SizedBox(
      width: 55,
      height: 55,
      child: RawMaterialButton(
        onPressed: onPressed,
        elevation: 0,
        fillColor: brightness == Brightness.dark ? Colors.grey[700] : const Color(0xFFF3F3F8), 
        shape: const CircleBorder(),
        child: Icon(icon, color: brightness == Brightness.dark ? Colors.white : Colors.black54, size: 28),
      ),
    );
  }

  void _calculateAndNavigate() async {
    final controller = Provider.of<BmiController>(context, listen: false);
    
    await controller.saveEntry(
      weightKg: _weightKg,
    );

    if (!mounted) return;

    if (controller.history.isNotEmpty) {
      final latestEntry = controller.history.first;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ResultScreen(entry: latestEntry),
        ),
      );
    }
  }
}
