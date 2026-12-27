enum AedStatus { operational, needsCheck, outOfService }

enum AedSource { dataGovSg, verifiedRegistry }

class AedUnit {
  final String id;
  final String buildingName;
  final String locationDescription;
  final String floorLevel;
  final String unitNumber;
  final String postalCode;
  final String district;
  final double lat;
  final double lng;
  final bool is24Hours;
  final AedStatus status;
  final String batteryExpiry;
  final String padExpiry;
  final AedSource source;

  const AedUnit({
    required this.id,
    required this.buildingName,
    required this.locationDescription,
    required this.floorLevel,
    required this.unitNumber,
    required this.postalCode,
    required this.district,
    required this.lat,
    required this.lng,
    required this.is24Hours,
    required this.status,
    required this.batteryExpiry,
    required this.padExpiry,
    required this.source,
  });

  String get statusLabel {
    switch (status) {
      case AedStatus.operational:
        return 'Operational';
      case AedStatus.needsCheck:
        return 'Needs Check';
      case AedStatus.outOfService:
        return 'Out of Service';
    }
  }
}

class RankedAed {
  final AedUnit unit;
  final double distanceKm;

  const RankedAed({required this.unit, required this.distanceKm});
}
