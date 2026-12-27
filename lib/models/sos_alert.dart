enum HelperMissionType { fetchAed, performCpr }

enum SosFlowStage { idle, sosBroadcasted, incomingAlert, navigating, thankYou }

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
  final String district;
  final String postalCode;
  final int completedDrills;

  const MobileUserProfile({
    required this.displayName,
    required this.email,
    required this.district,
    required this.postalCode,
    required this.completedDrills,
  });

  MobileUserProfile copyWith({
    String? displayName,
    String? email,
    String? district,
    String? postalCode,
    int? completedDrills,
  }) {
    return MobileUserProfile(
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      district: district ?? this.district,
      postalCode: postalCode ?? this.postalCode,
      completedDrills: completedDrills ?? this.completedDrills,
    );
  }

  Map<String, dynamic> toJson() => {
        'displayName': displayName,
        'email': email,
        'district': district,
        'postalCode': postalCode,
        'completedDrills': completedDrills,
      };

  factory MobileUserProfile.fromJson(Map<String, dynamic> json) {
    return MobileUserProfile(
      displayName: json['displayName'] as String? ?? 'Wei Ming Tan',
      email: json['email'] as String? ?? 'volunteer@sgsafety.sg',
      district: json['district'] as String? ?? 'Bishan Central',
      postalCode: json['postalCode'] as String? ?? '579837',
      completedDrills: json['completedDrills'] as int? ?? 3,
    );
  }
}
