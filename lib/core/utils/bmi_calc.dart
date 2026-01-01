
class BMICalc {
  /// Calculates BMI using the standard formula: weight (kg) / height (m)^2
  /// Sex and age do NOT affect the formula itself.
  static double calculateBMI(double heightCm, double weightKg) {
    if (heightCm <= 0 || weightKg <= 0) return 0.0;
    
    final double heightM = heightCm / 100;
    final double result = weightKg / (heightM * heightM);
    // Return rounded to 1 decimal place matching requirements
    return double.parse(result.toStringAsFixed(1));
  }

  /// Determines the BMI category message based on age.
  /// 
  /// Rules:
  /// Age >= 20: Standard categories (Underweight, Normal, Overweight, Obese)
  /// Age < 20: "BMI calculated. For under 20, classification depends on age- and sex-specific growth charts."
  static String getBMICategory(double bmi, int age) {
    if (age < 20) {
      return "BMI calculated. For under 20, classification depends on age- and sex-specific growth charts.";
    }

    if (bmi < 18.5) {
      return 'Underweight';
    } else if (bmi < 25) {
      return 'Normal';
    } else if (bmi < 30) {
      return 'Overweight';
    } else {
      return 'Obese';
    }
  }

  /// Helper to check if the gauge should be shown (Only for adults)
  static bool shouldShowGauge(int age) {
    return age >= 20;
  }
}
