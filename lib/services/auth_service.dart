import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static FirebaseAuth auth = FirebaseAuth.instance;

  static User? getCurrentUser() {
    return auth.currentUser;
  }

  static String getUserName() {
    User? user = auth.currentUser;
    if (user == null) return 'Athlete';
    if (user.displayName == null) return 'Athlete';
    if (user.displayName!.isEmpty) return 'Athlete';
    return user.displayName!;
  }

  static String getUserEmail() {
    User? user = auth.currentUser;
    if (user == null) return '';
    return user.email ?? '';
  }

  static String getUserId() {
    User? user = auth.currentUser;
    if (user == null) return '';
    return user.uid;
  }

  static Future<void> register(
    String name,
    String email,
    String password,
  ) async {
    UserCredential result = await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await result.user!.updateDisplayName(name.trim());
  }

  static Future<void> signIn(String email, String password) async {
    await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  static Future<void> signOut() async {
    await auth.signOut();
  }

  static String readableError(FirebaseAuthException error) {
    if (error.code == 'email-already-in-use') {
      return 'An account already exists with this email.';
    }
    if (error.code == 'weak-password') {
      return 'Password must be at least 6 characters.';
    }
    if (error.code == 'invalid-email') {
      return 'That email address is not valid.';
    }
    if (error.code == 'operation-not-allowed') {
      return 'Email sign-in is off in the Firebase Console.';
    }
    if (error.code == 'network-request-failed') {
      return 'No internet connection.';
    }
    if (error.code == 'invalid-credential' ||
        error.code == 'wrong-password' ||
        error.code == 'user-not-found') {
      return 'Wrong email or password.';
    }
    return 'Sign in failed (${error.code}).';
  }
}
