import 'dart:convert';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:news_app_clean_architecture/features/local_news/domain/repository/location_repository.dart';

/// [Architecture rule 1.2.3] ONLY place that imports geolocator, google_generative_ai,
/// and makes calls to the Nominatim geocoding API.
abstract class LocationDataSource {
  Future<Position> getCurrentPosition();
  Future<String?> extractPlaceNameFromText(String title, String description);
  Future<({double lat, double lng, String label})?> geocodePlace(String placeName);
}

class LocationDataSourceImpl implements LocationDataSource {
  final GenerativeModel _gemini;
  final http.Client _httpClient;

  LocationDataSourceImpl({
    required GenerativeModel gemini,
    required http.Client httpClient,
  })  : _gemini = gemini,
        _httpClient = httpClient;

  // ── GPS ───────────────────────────────────────────────────────────────────

  @override
  Future<Position> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw const LocationPermissionDeniedException();

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const LocationPermissionDeniedException();
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 10),
      ),
    );
  }

  // ── Gemini NER ────────────────────────────────────────────────────────────

  /// Sends article title + description to Gemini and asks it to extract the
  /// city/country WHERE the event happened. Returns null if uncertain.
  @override
  Future<String?> extractPlaceNameFromText(
      String title, String description) async {
    // ── Regex fallback first (fast, free, offline) ─────────────────────────
    final regexResult = _regexExtractPlace('$title $description');
    if (regexResult != null) return regexResult;

    // ── Gemini primary ─────────────────────────────────────────────────────
    try {
      final prompt = '''
You are a location extraction assistant for a news app.
Given a news headline and description, identify the PRIMARY geographic location 
(city, region, or country) where the events described HAPPENED.

Rules:
- Reply with ONLY the place name — nothing else, no explanation
- Be as specific as possible (prefer city over country)
- Return the most prominent location if multiple are mentioned
- Do NOT return the journalist or reporter's home city
- If you truly cannot determine a location, reply with exactly: UNKNOWN

Headline: $title
Description: ${description.isEmpty ? '(none)' : description}

Location:''';

      final response = await _gemini.generateContent([Content.text(prompt)]);
      final text = response.text?.trim() ?? '';
      if (text.isEmpty || text.toUpperCase() == 'UNKNOWN') return null;
      // Sanitise: take first line only, strip punctuation
      return text.split('\n').first.replaceAll(RegExp(r'[^\w\s,]'), '').trim();
    } catch (_) {
      return null; // Gemini unavailable — silent fail, regex already tried
    }
  }

  // ── Nominatim geocoder (OSM, free, no key) ────────────────────────────────

  @override
  Future<({double lat, double lng, String label})?> geocodePlace(
      String placeName) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/search'
        '?q=${Uri.encodeComponent(placeName)}&format=json&limit=1&addressdetails=1',
      );
      final response = await _httpClient.get(uri, headers: {
        'User-Agent': 'SymNewsApp/1.0 (contact@symnews.app)',
        'Accept-Language': 'en',
      });
      if (response.statusCode != 200) return null;

      final List<dynamic> data = jsonDecode(response.body);
      if (data.isEmpty) return null;

      final first = data[0] as Map<String, dynamic>;
      final lat = double.tryParse(first['lat'] as String? ?? '') ?? 0;
      final lng = double.tryParse(first['lon'] as String? ?? '') ?? 0;
      // Build a clean label: "City, Country" or just what Nominatim gives us
      final address = first['address'] as Map<String, dynamic>? ?? {};
      final city = address['city'] as String? ??
          address['town'] as String? ??
          address['village'] as String? ??
          address['county'] as String? ??
          '';
      final country = address['country'] as String? ?? '';
      final label = city.isNotEmpty && country.isNotEmpty
          ? '$city, $country'
          : (first['display_name'] as String? ?? placeName);

      if (lat == 0 && lng == 0) return null;
      return (lat: lat, lng: lng, label: label);
    } catch (_) {
      return null;
    }
  }

  // ── Regex fallback ─────────────────────────────────────────────────────────
  // Fast, offline extraction for 50 well-known news hotspots.

  static final _kPlacePatterns = <RegExp, String>{
    // Middle East
    RegExp(r'\biran\b', caseSensitive: false): 'Tehran, Iran',
    RegExp(r'\bisrael\b', caseSensitive: false): 'Jerusalem, Israel',
    RegExp(r'\bgaza\b', caseSensitive: false): 'Gaza',
    RegExp(r'\bpalestine\b', caseSensitive: false): 'West Bank, Palestine',
    RegExp(r'\blebanon\b', caseSensitive: false): 'Beirut, Lebanon',
    RegExp(r'\bsyria\b', caseSensitive: false): 'Damascus, Syria',
    RegExp(r'\biraq\b', caseSensitive: false): 'Baghdad, Iraq',
    RegExp(r'\bsaudi\b', caseSensitive: false): 'Riyadh, Saudi Arabia',
    // Europe
    RegExp(r'\bukraine\b', caseSensitive: false): 'Kyiv, Ukraine',
    RegExp(r'\brussia\b', caseSensitive: false): 'Moscow, Russia',
    RegExp(r'\bkyiv\b|\bkiev\b', caseSensitive: false): 'Kyiv, Ukraine',
    RegExp(r'\bmoscow\b', caseSensitive: false): 'Moscow, Russia',
    RegExp(r'\blondon\b', caseSensitive: false): 'London, UK',
    RegExp(r'\bparis\b', caseSensitive: false): 'Paris, France',
    RegExp(r'\bberlin\b', caseSensitive: false): 'Berlin, Germany',
    RegExp(r'\brome\b', caseSensitive: false): 'Rome, Italy',
    // Americas
    RegExp(r'\bwashington\b', caseSensitive: false): 'Washington DC, USA',
    RegExp(r'\bnew york\b|\bnyc\b', caseSensitive: false): 'New York, USA',
    RegExp(r'\blos angeles\b|\b\bL\.?A\.?\b', caseSensitive: false):
        'Los Angeles, USA',
    RegExp(r'\bchicago\b', caseSensitive: false): 'Chicago, USA',
    RegExp(r'\bmexico city\b', caseSensitive: false): 'Mexico City, Mexico',
    RegExp(r'\bbrasilia\b|\bbrazil\b', caseSensitive: false):
        'Brasília, Brazil',
    RegExp(r'\bbogot[aá]\b|\bcolombia\b', caseSensitive: false):
        'Bogotá, Colombia',
    // Asia
    RegExp(r'\bbeijing\b', caseSensitive: false): 'Beijing, China',
    RegExp(r'\bshanghai\b', caseSensitive: false): 'Shanghai, China',
    RegExp(r'\btaiwan\b', caseSensitive: false): 'Taipei, Taiwan',
    RegExp(r'\btokyo\b|\bjapan\b', caseSensitive: false): 'Tokyo, Japan',
    RegExp(r'\bseoul\b|\bsouth korea\b', caseSensitive: false):
        'Seoul, South Korea',
    RegExp(r'\bnorth korea\b|\bpyongyang\b', caseSensitive: false):
        'Pyongyang, North Korea',
    RegExp(r'\bindia\b|\bnew delhi\b', caseSensitive: false):
        'New Delhi, India',
    RegExp(r'\bmumbai\b', caseSensitive: false): 'Mumbai, India',
    RegExp(r'\bpakistan\b', caseSensitive: false): 'Islamabad, Pakistan',
    RegExp(r'\bafghanistan\b', caseSensitive: false): 'Kabul, Afghanistan',
    // Africa
    RegExp(r'\bsouth africa\b', caseSensitive: false):
        'Johannesburg, South Africa',
    RegExp(r'\bnairobi\b|\bkenya\b', caseSensitive: false): 'Nairobi, Kenya',
    RegExp(r'\bnigeria\b|\blogos\b', caseSensitive: false): 'Lagos, Nigeria',
    RegExp(r'\bethiopia\b', caseSensitive: false): 'Addis Ababa, Ethiopia',
    RegExp(r'\bsudan\b', caseSensitive: false): 'Khartoum, Sudan',
    RegExp(r'\egipt\b|\bcairo\b', caseSensitive: false): 'Cairo, Egypt',
  };

  String? _regexExtractPlace(String text) {
    for (final entry in _kPlacePatterns.entries) {
      if (entry.key.hasMatch(text)) return entry.value;
    }
    return null;
  }

  // ── Distance helper (Haversine formula) ──────────────────────────────────

  static double distanceBetweenKm(
      double lat1, double lng1, double lat2, double lng2) {
    const r = 6371.0; // Earth radius in km
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  static double _toRad(double deg) => deg * (pi / 180);
}
