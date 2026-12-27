import 'package:flutter_test/flutter_test.dart';
import 'package:sgsafety_mobile/data/sg_aed_fallback.dart';
import 'package:sgsafety_mobile/models/aed_unit.dart';
import 'package:sgsafety_mobile/services/aed_service.dart';

void main() {
  group('AedService', () {
    test('parses live data.gov.sg Pascal_Snake_Case record accurately', () {
      final parsed = AedService.parseLiveRecord({
        '_id': 1,
        'Postal_Code': '579837',
        'Building_Name': 'Junction 8 Shopping Centre',
        'Location_Description': 'Level 1 Fire Command Centre',
      }, 0);

      expect(parsed, isNotNull);
      expect(parsed!.postalCode, '579837');
      expect(parsed.buildingName, 'Junction 8 Shopping Centre');
      expect(parsed.floorLevel, 'Level 1');
      expect(parsed.is24Hours, isTrue);
      expect(parsed.source, AedSource.dataGovSg);
    });

    test('ranks closest operational AED first near Bishan MRT', () {
      final ranked = AedService.rankByDistance(
        units: fallbackSgAeds,
        originLat: 1.3506,
        originLng: 103.8485,
        onlyOperational: true,
      );

      expect(ranked, isNotEmpty);
      expect(ranked.first.unit.buildingName, 'Junction 8 Shopping Centre');
      expect(ranked.first.distanceKm, lessThan(0.05));
    });

    test('builds strict https Google Maps walking URI', () {
      final uri = AedService.buildGoogleMapsUri(1.3506, 103.8485);
      expect(uri.scheme, 'https');
      expect(uri.host, 'www.google.com');
      expect(uri.queryParameters['travelmode'], 'walking');
    });
  });
}
