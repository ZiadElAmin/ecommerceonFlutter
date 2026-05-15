import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // Firebase Auth instance
  FirebaseAuth auth = FirebaseAuth.instance;

  // Login with email and password
  Future<User?> login(String email, String password) async {
    UserCredential result = await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user;
  }

  // Register a new account
  Future<User?> register(String email, String password) async {
    UserCredential result = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user;
  }

  // Logout
  Future<void> logout() async {
    await auth.signOut();
  }

  // Get the currently logged in user
  User? getCurrentUser() {
    return auth.currentUser;
  }
}
