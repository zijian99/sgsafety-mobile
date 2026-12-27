enum HelperMissionType { fetchAed, performCpr }

/// 完整还原原版 Android 流程并补齐两段接力导航：
/// idle -> (收到通知点击) confirmHelp -> chooseMission
///   -> fetchAed: navigatingToAed (阶段1) -> navigatingToVictim (阶段2) -> thankYou
///   -> performCpr: navigatingToVictim -> thankYou
enum SosFlowStage {
  idle,
  sosBroadcasted,
  confirmHelp,
  chooseMission,
  navigatingToAed,
  navigatingToVictim,
  thankYou,
}

class DistressIncident {
  final String id;
  final String callerName;
  final String locationLabel;
  final String postalCode;
  final double lat;
  final double lng;
  final int distanceMeters;
  final int notifiedVolunteers;
  final String summary;

  const DistressIncident({
    required this.id,
    required this.callerName,
    required this.locationLabel,
    required this.postalCode,
    required this.lat,
    required this.lng,
    required this.distanceMeters,
    required this.notifiedVolunteers,
    required this.summary,
  });
}

class CprCertificate {
  final bool isCertified;
  final String certificateId;
  final String provider;
  final String expiryDate;
  final String holderName;

  const CprCertificate({
    required this.isCertified,
    required this.certificateId,
    required this.provider,
    required this.expiryDate,
    required this.holderName,
  });

  bool get isExpired {
    final parsed = DateTime.tryParse(expiryDate);
    if (parsed == null) return false;
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    return !parsed.isAfter(todayDate);
  }

  CprCertificate copyWith({
    bool? isCertified,
    String? certificateId,
    String? provider,
    String? expiryDate,
    String? holderName,
  }) {
    return CprCertificate(
      isCertified: isCertified ?? this.isCertified,
      certificateId: certificateId ?? this.certificateId,
      provider: provider ?? this.provider,
      expiryDate: expiryDate ?? this.expiryDate,
      holderName: holderName ?? this.holderName,
    );
  }

  Map<String, dynamic> toJson() => {
        'isCertified': isCertified,
        'certificateId': certificateId,
        'provider': provider,
        'expiryDate': expiryDate,
        'holderName': holderName,
      };

  factory CprCertificate.fromJson(Map<String, dynamic> json) {
    return CprCertificate(
      isCertified: json['isCertified'] as bool? ?? true,
      certificateId: json['certificateId'] as String? ?? 'SRFAC-BCLS-2026-8841',
      provider: json['provider'] as String? ?? 'Singapore Heart Foundation',
      expiryDate: json['expiryDate'] as String? ?? '2028-06-30',
      holderName: json['holderName'] as String? ?? 'Wei Ming Tan',
    );
  }
}

class MobileUserProfile {
  final String displayName;
  final String email;
  final String contactNumber;
  final String district;
  final String postalCode;
  final String iceContactName;
  final String iceContactPhone;
  final bool alertsEnabled;
  final int alertRadiusMeters;
  final int completedDrills;

  const MobileUserProfile({
    required this.displayName,
    required this.email,
    required this.contactNumber,
    required this.district,
    required this.postalCode,
    required this.iceContactName,
    required this.iceContactPhone,
    required this.alertsEnabled,
    required this.alertRadiusMeters,
    required this.completedDrills,
  });

  MobileUserProfile copyWith({
    String? displayName,
    String? email,
    String? contactNumber,
    String? district,
    String? postalCode,
    String? iceContactName,
    String? iceContactPhone,
    bool? alertsEnabled,
    int? alertRadiusMeters,
    int? completedDrills,
  }) {
    return MobileUserProfile(
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      contactNumber: contactNumber ?? this.contactNumber,
      district: district ?? this.district,
      postalCode: postalCode ?? this.postalCode,
      iceContactName: iceContactName ?? this.iceContactName,
      iceContactPhone: iceContactPhone ?? this.iceContactPhone,
      alertsEnabled: alertsEnabled ?? this.alertsEnabled,
      alertRadiusMeters: alertRadiusMeters ?? this.alertRadiusMeters,
      completedDrills: completedDrills ?? this.completedDrills,
    );
  }

  Map<String, dynamic> toJson() => {
        'displayName': displayName,
        'email': email,
        'contactNumber': contactNumber,
        'district': district,
        'postalCode': postalCode,
        'iceContactName': iceContactName,
        'iceContactPhone': iceContactPhone,
        'alertsEnabled': alertsEnabled,
        'alertRadiusMeters': alertRadiusMeters,
        'completedDrills': completedDrills,
      };

  factory MobileUserProfile.fromJson(Map<String, dynamic> json) {
    return MobileUserProfile(
      displayName: json['displayName'] as String? ?? 'Wei Ming Tan',
      email: json['email'] as String? ?? 'volunteer@sgsafety.sg',
      contactNumber: json['contactNumber'] as String? ?? '91234567',
      district: json['district'] as String? ?? 'Bishan Central',
      postalCode: json['postalCode'] as String? ?? '579837',
      iceContactName: json['iceContactName'] as String? ?? 'Mei Ling Tan',
      iceContactPhone: json['iceContactPhone'] as String? ?? '98765432',
      alertsEnabled: json['alertsEnabled'] as bool? ?? true,
      alertRadiusMeters: json['alertRadiusMeters'] as int? ?? 400,
      completedDrills: json['completedDrills'] as int? ?? 3,
    );
  }
}

class SimulatedPushNotification {
  final String title;
  final String body;
  final String payload;

  const SimulatedPushNotification({
    required this.title,
    required this.body,
    required this.payload,
  });
}
