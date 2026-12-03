import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/user_profile.dart';

class AppSessionManager extends ChangeNotifier {
  AppSessionManager._();

  static final AppSessionManager instance = AppSessionManager._();

  UserProfile? _currentUser;
  bool _isAuthenticated = false;
  bool _hasCompletedOnboarding = false;
  bool _isLoading = false;
  String? _errorMessage;
  final Set<String> _favoriteWorkshopIds = <String>{};

  UserProfile? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  List<String> get selectedInterests => _currentUser?.interests ?? const [];
  List<String> get favoriteWorkshopIds => _favoriteWorkshopIds.toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> initializeSession() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _resetAuthState();
    } else {
      _setAuthenticatedUser(user);
    }
    notifyListeners();
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
    String city = 'المدينة المنورة',
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw StateError('تعذر إنشاء الحساب.');
      }
      await user.updateDisplayName(name.trim());
      _setAuthenticatedUser(user, name: name.trim());
    } catch (error) {
      _errorMessage = _mapError(error);
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw StateError('تعذر تسجيل الدخول.');
      }
      _setAuthenticatedUser(user);
    } catch (error) {
      _errorMessage = _mapError(error);
      _isAuthenticated = false;
      _currentUser = null;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding(List<String> interests) async {
    if (_currentUser == null) {
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _currentUser = _currentUser!.copyWith(interests: interests);
      _hasCompletedOnboarding = true;
    } catch (error) {
      _errorMessage = _mapError(error);
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? phoneNumber,
    String? birthDate,
    String? gender,
    String? location,
    List<String>? interests,
  }) async {
    if (_currentUser == null) {
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _currentUser = _currentUser!.copyWith(
        name: name ?? _currentUser!.name,
        email: email ?? _currentUser!.email,
        phoneNumber: phoneNumber ?? _currentUser!.phoneNumber,
        birthDate: birthDate ?? _currentUser!.birthDate,
        gender: gender ?? _currentUser!.gender,
        location: location ?? _currentUser!.location,
        interests: interests ?? _currentUser!.interests,
      );
      _errorMessage = null;
    } catch (error) {
      _errorMessage = _mapError(error);
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    if (currentPassword.trim().isEmpty || newPassword.trim().isEmpty || confirmPassword.trim().isEmpty) {
      return false;
    }

    if (newPassword.length < 6) {
      return false;
    }

    if (newPassword != confirmPassword) {
      return false;
    }

    return true;
  }

  Future<void> toggleFavorite(String workshopId) async {
    if (!_isAuthenticated) {
      return;
    }

    final contains = _favoriteWorkshopIds.contains(workshopId);
    if (contains) {
      _favoriteWorkshopIds.remove(workshopId);
    } else {
      _favoriteWorkshopIds.add(workshopId);
    }

    notifyListeners();
  }

  bool isFavorite(String workshopId) => _favoriteWorkshopIds.contains(workshopId);

  Future<void> refreshFavorites() async {
    if (!_isAuthenticated) {
      return;
    }

    notifyListeners();
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    _resetAuthState();
    notifyListeners();
  }

  void _setAuthenticatedUser(User user, {String? name}) {
    _currentUser = UserProfile(
      id: user.uid,
      name: name ?? user.displayName ?? 'مستخدم ArtHub',
      email: user.email ?? '',
      location: 'المدينة المنورة',
    );
    _isAuthenticated = true;
    _hasCompletedOnboarding = false;
    _errorMessage = null;
  }

  void _resetAuthState() {
    _currentUser = null;
    _isAuthenticated = false;
    _hasCompletedOnboarding = false;
    _favoriteWorkshopIds.clear();
    _errorMessage = null;
    _isLoading = false;
  }

  String _mapError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'يرجى إدخال بريد إلكتروني صحيح.';
        case 'email-already-in-use':
          return 'هذا البريد الإلكتروني مسجل بالفعل.';
        case 'weak-password':
          return 'يجب أن تكون كلمة المرور 6 أحرف على الأقل.';
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
        case 'user-disabled':
          return 'تم تعطيل هذا الحساب.';
        case 'network-request-failed':
          return 'تعذر الاتصال بالإنترنت. حاول مرة أخرى.';
      }
    }

    final message = error.toString();

    if (message.contains('Invalid login credentials') || message.contains('invalid login credentials')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
    }

    if (message.contains('Email') && message.contains('already')) {
      return 'هذا البريد الإلكتروني مسجل بالفعل.';
    }

    if (message.contains('password') && message.contains('6')) {
      return 'يجب أن تكون كلمة المرور 6 أحرف على الأقل.';
    }

    if (message.contains('session') || message.contains('جلسة')) {
      return 'لم يتم العثور على جلسة نشطة.';
    }

    return 'حدث خطأ أثناء العملية. حاول مرة أخرى.';
  }
}
