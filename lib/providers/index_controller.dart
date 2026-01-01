import 'dart:async';
import 'package:flutter/material.dart';
import '../core/models/bmi_entry.dart';
import '../core/utils/bmi_calc.dart';
import '../core/repositories/bmi_repository.dart';
import 'auth_controller.dart';

// BmiController manages BMI history
class BmiController extends ChangeNotifier {
  final BmiRepository _repository = BmiRepository();
  
  AuthController? _auth;
  List<BmiEntry> _history = [];
  StreamSubscription<List<BmiEntry>>? _subscription;
  bool _isLoading = false;

  List<BmiEntry> get history => List.unmodifiable(_history);
  bool get isLoading => _isLoading;

  // Initialize the controller to listen to auth state changes
  void updateAuth(AuthController auth) {
    _auth = auth;
    _subscribeToHistory();
    notifyListeners();
  }

  // Subscribe to BMI history changes
  void _subscribeToHistory() {
    _subscription?.cancel();
    final user = _auth?.firebaseUser;
    // If user is not authenticated, clear history
    if (user == null) {
      _history = [];
      notifyListeners();
      return;
    }
    // If user is authenticated, subscribe to history changes
    _isLoading = true;
    notifyListeners();
    // Listen to history changes
    _subscription = _repository.getEntries(user.uid).listen((entries) {
      _history = entries;
      _isLoading = false;
      notifyListeners();
    }, onError: (e) {
      debugPrint("Error fetching history: $e");
      _isLoading = false;
      notifyListeners();
    });
  }

  // Save a new BMI entry
  Future<void> saveEntry({
    required double weightKg,
  }) async {
    final user = _auth?.currentUserModel;
    if (user == null) return;

    final double bmi = BMICalc.calculateBMI(user.heightCm, weightKg);
    final String category = BMICalc.getBMICategory(bmi, user.age);
    // Create new BMI entry
    final newEntry = BmiEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: user.uid,
      sex: user.sex,
      age: user.age,
      heightCm: user.heightCm,
      weightKg: weightKg,
      bmi: bmi,
      category: category,
      createdAt: DateTime.now(),
    );

    await _repository.addEntry(newEntry);
  }
  // Clear BMI history
  Future<void> clearHistory() async {
    final user = _auth?.firebaseUser;
    if (user == null) return;
    await _repository.clearHistory(user.uid);
  }
  // Delete a BMI entry
  Future<void> deleteEntry(String id) async {
    await _repository.deleteEntry(id);
  }
  // Insert a BMI entry at a specific index
  Future<void> insertEntryAt(int index, BmiEntry entry) async {
    await _repository.addEntry(entry);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
