import 'dart:convert';

import 'package:sgsafety_mobile/models/sos_alert.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStoreService {
  static const _profileKey = 'sgsafety_mobile_profile_v2';
  static const _certKey = 'sgsafety_mobile_cert_v2';
  static const _fontScaleKey = 'sgsafety_mobile_font_scale_v1';
  static const _highContrastKey = 'sgsafety_mobile_contrast_v1';
  static const _signedInKey = 'sgsafety_mobile_signed_in_v1';

  static const MobileUserProfile defaultProfile = MobileUserProfile(
    displayName: 'Wei Ming Tan',
    email: 'volunteer@sgsafety.sg',
    contactNumber: '91234567',
    district: 'Bishan Central',
    postalCode: '579837',
    iceContactName: 'Mei Ling Tan',
    iceContactPhone: '98765432',
    alertsEnabled: true,
    alertRadiusMeters: 400,
    completedDrills: 3,
  );

  static const CprCertificate defaultCertificate = CprCertificate(
    isCertified: true,
    certificateId: 'SRFAC-BCLS-2026-8841',
    provider: 'Singapore Heart Foundation',
    expiryDate: '2028-06-30',
    holderName: 'Wei Ming Tan',
  );

  Future<MobileUserProfile> loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_profileKey);
      if (raw == null || raw.isEmpty) return defaultProfile;
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) {
        return MobileUserProfile.fromJson(map);
      }
    } catch (_) {}
    return defaultProfile;
  }

  Future<void> saveProfile(MobileUserProfile profile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
    } catch (_) {}
  }

  Future<CprCertificate> loadCertificate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_certKey);
      if (raw == null || raw.isEmpty) return defaultCertificate;
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) {
        return CprCertificate.fromJson(map);
      }
    } catch (_) {}
    return defaultCertificate;
  }

  Future<void> saveCertificate(CprCertificate cert) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_certKey, jsonEncode(cert.toJson()));
    } catch (_) {}
  }

  Future<({double fontScale, bool highContrast})> loadDisplayPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return (
        fontScale: prefs.getDouble(_fontScaleKey) ?? 1.0,
        highContrast: prefs.getBool(_highContrastKey) ?? false,
      );
    } catch (_) {
      return (fontScale: 1.0, highContrast: false);
    }
  }

  Future<void> saveDisplayPrefs({required double fontScale, required bool highContrast}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_fontScaleKey, fontScale);
      await prefs.setBool(_highContrastKey, highContrast);
    } catch (_) {}
  }

  Future<bool> loadSignedIn() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_signedInKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveSignedIn(bool signedIn) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_signedInKey, signedIn);
    } catch (_) {}
  }

  Future<void> resetAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_profileKey);
      await prefs.remove(_certKey);
      await prefs.remove(_fontScaleKey);
      await prefs.remove(_highContrastKey);
      await prefs.remove(_signedInKey);
    } catch (_) {}
  }
}
