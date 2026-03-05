/// Static dictionary mapping well-known location names to their coordinates.
///
/// [Architecture rule 2.1] Pure Dart, no external imports (domain layer rule).
///
/// Key = lowercase location name (country, capital, or major city).
/// Value = record of (latitude, longitude, human-readable label).
///
/// Coverage: ~90 entries spanning major news-generating regions.
class LocationDictionary {
  LocationDictionary._();

  /// Returns the coordinate entry for [name], or `null` if not found.
  static ({double lat, double lng, String label})? lookup(String name) {
    return _entries[name.toLowerCase()];
  }

  /// Scans [text] and returns the **first** matching location entry.
  /// Checks longer names first to avoid false positives (e.g. "new york"
  /// before "york").
  static ({double lat, double lng, String label})? extractFrom(String text) {
    final lower = text.toLowerCase();
    for (final key in _sortedKeys) {
      if (lower.contains(key)) return _entries[key]!;
    }
    return null;
  }

  // Sorted by length descending so longer matches win.
  static late final List<String> _sortedKeys = _entries.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));

  static const _entries = <String, ({double lat, double lng, String label})>{
    // ── North America ─────────────────────────────────────────────────────
    'united states': (lat: 39.83, lng: -98.58, label: 'United States'),
    'washington d.c.': (lat: 38.90, lng: -77.04, label: 'Washington D.C.'),
    'washington': (lat: 38.90, lng: -77.04, label: 'Washington D.C.'),
    'new york': (lat: 40.71, lng: -74.01, label: 'New York'),
    'los angeles': (lat: 34.05, lng: -118.24, label: 'Los Angeles'),
    'chicago': (lat: 41.88, lng: -87.63, label: 'Chicago'),
    'houston': (lat: 29.76, lng: -95.37, label: 'Houston'),
    'san francisco': (lat: 37.77, lng: -122.42, label: 'San Francisco'),
    'miami': (lat: 25.76, lng: -80.19, label: 'Miami'),
    'seattle': (lat: 47.61, lng: -122.33, label: 'Seattle'),
    'boston': (lat: 42.36, lng: -71.06, label: 'Boston'),
    'atlanta': (lat: 33.75, lng: -84.39, label: 'Atlanta'),
    'dallas': (lat: 32.78, lng: -96.80, label: 'Dallas'),
    'canada': (lat: 56.13, lng: -106.35, label: 'Canada'),
    'toronto': (lat: 43.65, lng: -79.38, label: 'Toronto'),
    'ottawa': (lat: 45.42, lng: -75.70, label: 'Ottawa'),
    'mexico': (lat: 23.63, lng: -102.55, label: 'Mexico'),
    'mexico city': (lat: 19.43, lng: -99.13, label: 'Mexico City'),

    // ── South America ─────────────────────────────────────────────────────
    'brazil': (lat: -14.24, lng: -51.93, label: 'Brazil'),
    'argentina': (lat: -38.42, lng: -63.62, label: 'Argentina'),
    'buenos aires': (lat: -34.60, lng: -58.38, label: 'Buenos Aires'),
    'colombia': (lat: 4.57, lng: -74.30, label: 'Colombia'),
    'bogota': (lat: 4.71, lng: -74.07, label: 'Bogotá'),
    'chile': (lat: -35.68, lng: -71.54, label: 'Chile'),
    'peru': (lat: -9.19, lng: -75.02, label: 'Peru'),
    'venezuela': (lat: 6.42, lng: -66.59, label: 'Venezuela'),

    // ── Europe ────────────────────────────────────────────────────────────
    'united kingdom': (lat: 55.38, lng: -3.44, label: 'United Kingdom'),
    'london': (lat: 51.51, lng: -0.13, label: 'London'),
    'france': (lat: 46.23, lng: 2.21, label: 'France'),
    'paris': (lat: 48.86, lng: 2.35, label: 'Paris'),
    'germany': (lat: 51.17, lng: 10.45, label: 'Germany'),
    'berlin': (lat: 52.52, lng: 13.41, label: 'Berlin'),
    'italy': (lat: 41.87, lng: 12.57, label: 'Italy'),
    'rome': (lat: 41.90, lng: 12.50, label: 'Rome'),
    'spain': (lat: 40.46, lng: -3.75, label: 'Spain'),
    'madrid': (lat: 40.42, lng: -3.70, label: 'Madrid'),
    'ukraine': (lat: 48.38, lng: 31.17, label: 'Ukraine'),
    'kyiv': (lat: 50.45, lng: 30.52, label: 'Kyiv'),
    'russia': (lat: 61.52, lng: 105.32, label: 'Russia'),
    'moscow': (lat: 55.76, lng: 37.62, label: 'Moscow'),
    'poland': (lat: 51.92, lng: 19.15, label: 'Poland'),
    'warsaw': (lat: 52.23, lng: 21.01, label: 'Warsaw'),
    'netherlands': (lat: 52.13, lng: 5.29, label: 'Netherlands'),
    'amsterdam': (lat: 52.37, lng: 4.90, label: 'Amsterdam'),
    'switzerland': (lat: 46.82, lng: 8.23, label: 'Switzerland'),
    'sweden': (lat: 60.13, lng: 18.64, label: 'Sweden'),
    'norway': (lat: 60.47, lng: 8.47, label: 'Norway'),
    'portugal': (lat: 39.40, lng: -8.22, label: 'Portugal'),
    'greece': (lat: 39.07, lng: 21.82, label: 'Greece'),
    'turkey': (lat: 38.96, lng: 35.24, label: 'Turkey'),
    'istanbul': (lat: 41.01, lng: 28.98, label: 'Istanbul'),

    // ── Middle East ───────────────────────────────────────────────────────
    'israel': (lat: 31.05, lng: 34.85, label: 'Israel'),
    'tel aviv': (lat: 32.09, lng: 34.78, label: 'Tel Aviv'),
    'jerusalem': (lat: 31.77, lng: 35.23, label: 'Jerusalem'),
    'iran': (lat: 32.43, lng: 53.69, label: 'Iran'),
    'tehran': (lat: 35.69, lng: 51.39, label: 'Tehran'),
    'iraq': (lat: 33.22, lng: 43.68, label: 'Iraq'),
    'baghdad': (lat: 33.31, lng: 44.37, label: 'Baghdad'),
    'saudi arabia': (lat: 23.89, lng: 45.08, label: 'Saudi Arabia'),
    'dubai': (lat: 25.20, lng: 55.27, label: 'Dubai'),
    'gaza': (lat: 31.35, lng: 34.31, label: 'Gaza'),
    'lebanon': (lat: 33.85, lng: 35.86, label: 'Lebanon'),
    'syria': (lat: 34.80, lng: 38.99, label: 'Syria'),
    'yemen': (lat: 15.55, lng: 48.52, label: 'Yemen'),
    'qatar': (lat: 25.35, lng: 51.18, label: 'Qatar'),

    // ── Asia ──────────────────────────────────────────────────────────────
    'china': (lat: 35.86, lng: 104.20, label: 'China'),
    'beijing': (lat: 39.90, lng: 116.41, label: 'Beijing'),
    'shanghai': (lat: 31.23, lng: 121.47, label: 'Shanghai'),
    'japan': (lat: 36.20, lng: 138.25, label: 'Japan'),
    'tokyo': (lat: 35.68, lng: 139.69, label: 'Tokyo'),
    'south korea': (lat: 35.91, lng: 127.77, label: 'South Korea'),
    'north korea': (lat: 40.34, lng: 127.51, label: 'North Korea'),
    'india': (lat: 20.59, lng: 78.96, label: 'India'),
    'new delhi': (lat: 28.61, lng: 77.21, label: 'New Delhi'),
    'mumbai': (lat: 19.08, lng: 72.88, label: 'Mumbai'),
    'pakistan': (lat: 30.38, lng: 69.35, label: 'Pakistan'),
    'taiwan': (lat: 23.70, lng: 120.96, label: 'Taiwan'),
    'hong kong': (lat: 22.32, lng: 114.17, label: 'Hong Kong'),
    'singapore': (lat: 1.35, lng: 103.82, label: 'Singapore'),
    'indonesia': (lat: -0.79, lng: 113.92, label: 'Indonesia'),
    'philippines': (lat: 12.88, lng: 121.77, label: 'Philippines'),
    'thailand': (lat: 15.87, lng: 100.99, label: 'Thailand'),
    'vietnam': (lat: 14.06, lng: 108.28, label: 'Vietnam'),
    'afghanistan': (lat: 33.94, lng: 67.71, label: 'Afghanistan'),

    // ── Africa ────────────────────────────────────────────────────────────
    'south africa': (lat: -30.56, lng: 22.94, label: 'South Africa'),
    'nigeria': (lat: 9.08, lng: 8.68, label: 'Nigeria'),
    'egypt': (lat: 26.82, lng: 30.80, label: 'Egypt'),
    'cairo': (lat: 30.04, lng: 31.24, label: 'Cairo'),
    'kenya': (lat: -0.02, lng: 37.91, label: 'Kenya'),
    'ethiopia': (lat: 9.15, lng: 40.49, label: 'Ethiopia'),
    'sudan': (lat: 12.86, lng: 30.22, label: 'Sudan'),
    'libya': (lat: 26.34, lng: 17.23, label: 'Libya'),
    'morocco': (lat: 31.79, lng: -7.09, label: 'Morocco'),

    // ── Oceania ───────────────────────────────────────────────────────────
    'australia': (lat: -25.27, lng: 133.78, label: 'Australia'),
    'sydney': (lat: -33.87, lng: 151.21, label: 'Sydney'),
    'new zealand': (lat: -40.90, lng: 174.89, label: 'New Zealand'),
  };
}
