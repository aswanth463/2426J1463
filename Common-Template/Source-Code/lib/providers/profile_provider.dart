import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/services.dart';

/// Manages local user profile state, input validation, and persistence.
class ProfileProvider extends ChangeNotifier {
  ProfileProvider({
    this._storageService = const ProfileStorageService(),
  });

  static const List<String> roleOptions = [
    'Citizen',
    'Student',
    'Professional',
    'Senior Citizen',
    'Business',
  ];

  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  final ProfileStorageService _storageService;

  UserProfile _profile = const UserProfile();
  bool _isLoaded = false;
  bool _isDisposed = false;

  UserProfile get profile => _profile;

  bool get isLoaded => _isLoaded;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _safeNotify() {
    if (!_isDisposed) notifyListeners();
  }

  static String? validateName(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) {
      return 'Please enter your name.';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    if (value.length > 60) {
      return 'Name must be 60 characters or fewer.';
    }
    return null;
  }

  static String? validateEmail(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) {
      return 'Please enter your email address.';
    }
    if (!_emailPattern.hasMatch(value)) {
      return 'Enter a valid email address (e.g. name@example.com).';
    }
    return null;
  }

  Future<void> load() async {
    try {
      _profile = await _storageService.load();
    } catch (_) {
      _profile = const UserProfile();
    }
    _isLoaded = true;
    _safeNotify();
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    String role = 'Citizen',
    String region = '',
  }) async {
    _profile = UserProfile(
      name: name.trim(),
      email: email.trim(),
      role: role.trim().isEmpty ? 'Citizen' : role.trim(),
      region: region.trim(),
      updatedAt: DateTime.now(),
    );
    _safeNotify();
    try {
      await _storageService.save(_profile);
    } catch (_) {
      // Keep UI responsive even if storage is unavailable.
    }
  }

  Future<void> resetProfile() async {
    _profile = const UserProfile();
    _safeNotify();
    try {
      await _storageService.clear();
    } catch (_) {
      // Ignore storage errors on reset.
    }
  }
}
