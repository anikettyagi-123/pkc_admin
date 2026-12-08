
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AdminAuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  final RxBool isChecking = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool isAuthorized = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      isChecking.value = true;

      // Google Sign-In must be initialized exactly once.
      await _googleSignIn.initialize();

      final User? user = _auth.currentUser;

      if (user != null) {
        isAuthorized.value = await _checkAdminAccess(user);
      }
    } catch (e) {
      errorMessage.value = 'Unable to initialize login. Please try again.';
    } finally {
      isChecking.value = false;
    }
  }

  Future<bool> _checkAdminAccess(User user) async {
    try {
      final String email = (user.email ?? '').trim().toLowerCase();

      if (email.isEmpty || !user.emailVerified) {
        return false;
      }

      final DocumentSnapshot<Map<String, dynamic>> document =
      await _firestore.collection('admins').doc(email).get();

      if (!document.exists) return false;

      final data = document.data();

      if (data == null) return false;

      final String registeredEmail =
      (data['email'] ?? '').toString().trim().toLowerCase();

      final String role = (data['role'] ?? '').toString().trim();

      final bool active = data['active'] == true;

      return registeredEmail == email &&
          role == 'admin' &&
          active;
    } catch (e) {
      errorMessage.value = 'Unable to verify admin access. Check your internet.';
      return false;
    }
  }

  Future<void> signInWithGoogle() async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;
      errorMessage.value = '';

      if (!_googleSignIn.supportsAuthenticate()) {
        errorMessage.value =
        'Google Sign-In is not supported on this platform.';
        return;
      }

      final GoogleSignInAccount googleUser =
      await _googleSignIn.authenticate();

      final GoogleSignInAuthentication googleAuth =
          googleUser.authentication;

      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('Google ID token was not returned.');
      }

      final OAuthCredential credential =
      GoogleAuthProvider.credential(
        idToken: idToken,
      );

      final UserCredential userCredential =
      await _auth.signInWithCredential(credential);

      final User? user = userCredential.user;

      if (user == null) {
        throw Exception('Unable to sign in with Google.');
      }

      final bool allowed = await _checkAdminAccess(user);

      if (!allowed) {
        await _auth.signOut();
        await _googleSignIn.signOut();

        isAuthorized.value = false;

        errorMessage.value =
        'Access denied. This Google account is not an active PKC administrator.';

        return;
      }

      isAuthorized.value = true;
    } on GoogleSignInException catch (e) {
      errorMessage.value = e.code == GoogleSignInExceptionCode.canceled
          ? 'Sign-in cancelled.'
          : 'Google Sign-In failed. Please try again.';
    } on FirebaseAuthException catch (e) {
      errorMessage.value = e.message ?? 'Firebase authentication failed.';
    } catch (e) {
      errorMessage.value = 'Sign-in failed. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      await _googleSignIn.signOut();

      isAuthorized.value = false;
      errorMessage.value = '';
    } catch (e) {
      errorMessage.value = 'Unable to sign out. Please try again.';
    }
  }
}
