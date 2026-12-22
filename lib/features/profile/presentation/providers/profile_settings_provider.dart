import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/repositories/profile_repository.dart';

export '../../data/models/profile_models.dart';

final profileRepositoryProvider = Provider((ref) => ProfileRepository());

class ProfileSettingsState {
  final int selectedCategoryIndex;
  final String firstName;
  final String lastName;
  final String email;
  final String mobile;
  final String gender;
  final String dob;
  final String language;
  final String timeZone;
  final Uint8List? photoBytes;
  final String? photoFileName;
  final bool isLoading;

  const ProfileSettingsState({
    this.selectedCategoryIndex = 0,
    this.firstName = 'SB',
    this.lastName = 'USER4',
    this.email = 'sbuser4@gstsof.com',
    this.mobile = '9477317208',
    this.gender = 'Male',
    this.dob = '',
    this.language = 'English',
    this.timeZone = 'India Standard Time (IST) — UTC+05:30',
    this.photoBytes,
    this.photoFileName,
    this.isLoading = false,
  });

  String get fullName => '${firstName.trim()} ${lastName.trim()}'.trim();

  String get initials {
    final f = firstName.trim();
    final l = lastName.trim();
    if (f.isNotEmpty && l.isNotEmpty) {
      return '${f[0]}${l[0]}'.toUpperCase();
    }
    if (f.length >= 2) return f.substring(0, 2).toUpperCase();
    return f.isNotEmpty ? f[0].toUpperCase() : 'SB';
  }

  ProfileSettingsState copyWith({
    int? selectedCategoryIndex,
    String? firstName,
    String? lastName,
    String? email,
    String? mobile,
    String? gender,
    String? dob,
    String? language,
    String? timeZone,
    Object? photoBytes = _sentinel,
    Object? photoFileName = _sentinel,
    bool? isLoading,
  }) {
    return ProfileSettingsState(
      selectedCategoryIndex: selectedCategoryIndex ?? this.selectedCategoryIndex,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      language: language ?? this.language,
      timeZone: timeZone ?? this.timeZone,
      photoBytes: photoBytes == _sentinel ? this.photoBytes : photoBytes as Uint8List?,
      photoFileName:
          photoFileName == _sentinel ? this.photoFileName : photoFileName as String?,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

const Object _sentinel = Object();

class ProfileSettingsNotifier extends StateNotifier<ProfileSettingsState> {
  static const _avatarPrefsKey = 'profile_avatar_b64';
  static const _avatarNameKey = 'profile_avatar_name';

  ProfileSettingsNotifier() : super(const ProfileSettingsState()) {
    _loadSavedPhoto();
  }

  Future<void> _loadSavedPhoto() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final b64 = prefs.getString(_avatarPrefsKey);
      if (b64 != null && b64.isNotEmpty) {
        final bytes = base64Decode(b64);
        final name = prefs.getString(_avatarNameKey) ?? 'profile_photo.jpg';
        state = state.copyWith(photoBytes: bytes, photoFileName: name);
      }
    } catch (_) {
      // Ignore corrupt cached image bytes
    }
  }

  Future<void> setProfilePhoto(Uint8List bytes, String fileName) async {
    state = state.copyWith(photoBytes: bytes, photoFileName: fileName);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_avatarPrefsKey, base64Encode(bytes));
      await prefs.setString(_avatarNameKey, fileName);
    } catch (_) {
      // In-memory state stays updated even if persistence fails
    }
  }

  Future<void> clearProfilePhoto() async {
    state = state.copyWith(photoBytes: null, photoFileName: null);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_avatarPrefsKey);
      await prefs.remove(_avatarNameKey);
    } catch (_) {}
  }

  void setCategoryIndex(int index) {
    state = state.copyWith(selectedCategoryIndex: index);
  }

  void updateField({
    String? firstName,
    String? lastName,
    String? email,
    String? mobile,
    String? gender,
    String? dob,
    String? language,
    String? timeZone,
  }) {
    state = state.copyWith(
      firstName: firstName,
      lastName: lastName,
      email: email,
      mobile: mobile,
      gender: gender,
      dob: dob,
      language: language,
      timeZone: timeZone,
    );
  }

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }
}

final profileSettingsNotifierProvider =
    StateNotifierProvider<ProfileSettingsNotifier, ProfileSettingsState>((ref) {
  return ProfileSettingsNotifier();
});
