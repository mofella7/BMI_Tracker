import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../core/models/user_model.dart';
import '../core/repositories/user_repository.dart';

// AuthController manages authentication state
class AuthController extends ChangeNotifier {
  // Used to: listen to auth state changes
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // Used to: fetch user profile & save user profile
  final UserRepository _userRepo = UserRepository();

// raw user data from Firebase
  User? _firebaseUser;
// user data the app needs
  UserModel? _currentUserModel;
  bool _isLoading = true;
// getters
  User? get firebaseUser => _firebaseUser;
  UserModel? get currentUserModel => _currentUserModel;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _firebaseUser != null;

// initialize the controller to listen to auth state changes
  AuthController() {
    _init();
  }

// listen to auth state changes
  void _init() {
    _auth.authStateChanges().listen((user) async {
      _firebaseUser = user;
      if (user != null) {
        // Fetch user profile
        _currentUserModel = await _userRepo.getUser(user.uid);
      } else {
        // User is signed out
        _currentUserModel = null;
      }
      // Update loading state
      _isLoading = false;
      // Notify listeners for UI updates
      notifyListeners();
    });
  }

// Sign in with email and password for existing users
  Future<String?> signIn(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      // AuthStateChanges will handle the rest
      return null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.message;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return "An error occurred";
    }
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String name,
    required int age,
    required String sex,
    required double heightCm,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      // Create Auth User
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      
      // Check if user was created
      if (userCredential.user != null) {
        // Create Firestore Profile
        final newUser = UserModel(
          uid: userCredential.user!.uid,
          email: email,
          name: name,
          age: age,
          sex: sex,
          heightCm: heightCm,
        );
        
        await _userRepo.saveUser(newUser);
        
        // Force refresh of model immediately so UI has it ready
        _currentUserModel = newUser;
      }
      
      return null;
    } on FirebaseAuthException catch (e) {
      _isLoading = false;
      notifyListeners();
      return e.message;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return "An error occurred";
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    _currentUserModel = null;
    notifyListeners();
  }
}
