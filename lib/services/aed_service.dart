import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:sgsafety_mobile/data/sg_aed_fallback.dart';
import 'package:sgsafety_mobile/models/aed_unit.dart';

class AedFetchResult {
  final List<AedUnit> units;
  final bool usedLiveApi;
  final int liveCount;

  const AedFetchResult({
    required this.units,
    required this.usedLiveApi,
    required this.liveCount,
  });
}

class PostalResult {
  final String postalCode;
  final String label;
  final double lat;
  final double lng;

  const PostalResult({
    required this.postalCode,
    required this.label,
    required this.lat,
    required this.lng,
  });
}

class AedService {
  static final Uri _dataGovUri = Uri.parse(
    'https://data.gov.sg/api/action/datastore_search?resource_id=cdab7435-7bf0-4fa4-a8bd-6cfd231ca73a&limit=40',
  );

  static double haversineKm(double lat1, double lng1, double lat2, double lng2) {
    double toRad(double d) => d * math.pi / 180.0;
    const earthKm = 6371.0;
    final dLat = toRad(lat2 - lat1);
    final dLng = toRad(lng2 - lng1);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(toRad(lat1)) * math.cos(toRad(lat2)) * math.pow(math.sin(dLng / 2), 2);
    return earthKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static String formatDistance(double km) {
    if (!km.isFinite || km < 0) return '—';
    if (km < 1.0) return '${(km * 1000).round()} m';
    return '${km.toStringAsFixed(2)} km';
  }

  static Uri buildGoogleMapsUri(double lat, double lng) {
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${lat.toStringAsFixed(6)},${lng.toStringAsFixed(6)}',
      'travelmode': 'walking',
    });
  }

  static AedUnit? parseLiveRecord(Map<String, dynamic> rec, int idx) {
    final rawPostal = (rec['Postal_Code'] ?? rec['postal_code'] ?? '').toString().replaceAll(RegExp(r'\D'), '');
    if (rawPostal.length < 5) return null;
    final postal = rawPostal.padLeft(6, '0').substring(0, 6);
    final building = (rec['Building_Name'] ?? rec['building_name'] ?? '').toString().trim();
    if (building.isEmpty) return null;
    final desc = (rec['Location_Description'] ?? rec['aed_location_description'] ?? '').toString().trim();

    final coords = resolvePostalSector(postal);
    final floorMatch = RegExp(r'(?:Level|Floor|Basement|B)\s*[-#]?\s*\d+', caseSensitive: false).firstMatch(desc);
    final floor = (rec['aed_location_floor_level']?.toString().trim().isNotEmpty ?? false)
        ? rec['aed_location_floor_level'].toString().trim()
        : (floorMatch?.group(0) ?? 'Level 1');

    return AedUnit(
      id: 'datagov-${rec['_id'] ?? idx}',
      buildingName: building,
      locationDescription: desc.isNotEmpty ? desc : 'Public AED Cabinet (SCDF Registry)',
      floorLevel: floor,
      unitNumber: (rec['unit_number']?.toString().trim().isNotEmpty ?? false)
          ? rec['unit_number'].toString().trim()
          : 'Public Access',
      postalCode: postal,
      district: coords.district,
      lat: coords.lat,
      lng: coords.lng,
      is24Hours: RegExp(r'fire command|lobby|mrt|bus|24|hdb|guard', caseSensitive: false)
          .hasMatch('$desc $building'),
      status: AedStatus.operational,
      batteryExpiry: '2028-06-30',
      padExpiry: '2027-12-31',
      source: AedSource.dataGovSg,
    );
  }

  Future<AedFetchResult> fetchSingaporeAeds({http.Client? client}) async {
    final merged = <String, AedUnit>{
      for (final unit in fallbackSgAeds) unit.id: unit,
    };
    final seenKeys = merged.values
        .map((u) => '${u.postalCode}-${u.buildingName.toLowerCase()}')
        .toSet();

    var usedLiveApi = false;
    var liveCount = 0;

    final httpClient = client ?? http.Client();
    try {
      final res = await httpClient
          .get(_dataGovUri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 5));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) {
          final result = decoded['result'];
          final records = result is Map<String, dynamic> ? result['records'] : null;
          if (records is List && records.isNotEmpty) {
            usedLiveApi = true;
            for (var i = 0; i < records.length; i++) {
              final item = records[i];
              if (item is! Map<String, dynamic>) continue;
              final parsed = parseLiveRecord(item, i);
              if (parsed == null) continue;
              final dedupe = '${parsed.postalCode}-${parsed.buildingName.toLowerCase()}';
              if (seenKeys.contains(dedupe)) continue;
              seenKeys.add(dedupe);
              merged[parsed.id] = parsed;
              liveCount++;
            }
          }
        }
      }
    } catch (_) {
      // 网络异常或限流时自动降级为内置新加坡真实 AED 数据集
    } finally {
      if (client == null) {
        httpClient.close();
      }
    }

    return AedFetchResult(
      units: merged.values.toList(),
      usedLiveApi: usedLiveApi,
      liveCount: liveCount,
    );
  }

  Future<PostalResult?> lookupPostalCode(String rawInput, {http.Client? client}) async {
    final postal = rawInput.replaceAll(RegExp(r'\D'), '');
    if (postal.length != 6) return null;

    final httpClient = client ?? http.Client();
    try {
      final uri = Uri.https('www.onemap.gov.sg', '/api/common/elastic/search', {
        'searchVal': postal,
        'returnGeom': 'Y',
        'getAddrDetails': 'Y',
        'pageNum': '1',
      });
      final res = await httpClient.get(uri).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) {
          final results = decoded['results'];
          if (results is List && results.isNotEmpty && results.first is Map<String, dynamic>) {
            final first = results.first as Map<String, dynamic>;
            final lat = double.tryParse((first['LATITUDE'] ?? '').toString());
            final lng = double.tryParse((first['LONGITUDE'] ?? '').toString());
            if (lat != null && lng != null) {
              final bld = (first['BUILDING'] ?? '').toString();
              final road = (first['ROAD_NAME'] ?? '').toString();
              final prefix = bld.isNotEmpty && bld != 'NIL' ? '$bld, ' : '';
              final labelRoad = road.isNotEmpty && road != 'NIL' ? road : 'Singapore';
              return PostalResult(
                postalCode: postal,
                label: '$prefix$labelRoad (S$postal)',
                lat: lat,
                lng: lng,
              );
            }
          }
        }
      }
    } catch (_) {
      // 跨域或离线时走内置 2 位邮编分区兜底
    } finally {
      if (client == null) {
        httpClient.close();
      }
    }

    final fallback = resolvePostalSector(postal);
    return PostalResult(
      postalCode: postal,
      label: '${fallback.district} (S$postal)',
      lat: fallback.lat,
      lng: fallback.lng,
    );
  }

  static List<RankedAed> rankByDistance({
    required List<AedUnit> units,
    required double originLat,
    required double originLng,
    bool only24h = false,
    bool onlyOperational = false,
    String query = '',
  }) {
    final q = query.trim().toLowerCase();
    final filtered = units.where((u) {
      if (only24h && !u.is24Hours) return false;
      if (onlyOperational && u.status != AedStatus.operational) return false;
      if (q.isEmpty) return true;
      return u.buildingName.toLowerCase().contains(q) ||
          u.locationDescription.toLowerCase().contains(q) ||
          u.district.toLowerCase().contains(q) ||
          u.postalCode.contains(q);
    });

    final ranked = filtered
        .map((u) => RankedAed(unit: u, distanceKm: haversineKm(originLat, originLng, u.lat, u.lng)))
        .toList();
    ranked.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return ranked;
  }
}
