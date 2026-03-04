// ─── NewsAPI ─────────────────────────────────────────────────────────────────
const String newsAPIBaseURL = 'https://newsapi.org/v2';
const String newsAPIKey = 'ff957763c54c44d8b00e5e082bc76cb0';
const String countryQuery = 'us';
const String categoryQuery = 'general';

// ─── Gemini AI ────────────────────────────────────────────────────────────────
const String geminiApiKey = 'AIzaSyDpa2o1PR7m4uWiGp2-7L58iqzAperXH5M';
const String geminiBaseUrl =
    'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

// ─── Assets ──────────────────────────────────────────────────────────────────
const String kDefaultImage =
    'https://images.unsplash.com/photo-1504711434969-e33886168f5c?w=800&auto=format&fit=crop';

// ─── App Categories ──────────────────────────────────────────────────────────
const List<String> kNewsCategories = [
  'general',
  'technology',
  'politics',
  'sports',
  'health',
  'science',
  'entertainment',
  'wholesome',
];

const List<String> kCategoryLabels = [
  'General',
  'Technology',
  'Politics',
  'Sports',
  'Health',
  'Science',
  'Entertainment',
  'Wholesome',
];

// ─── Firebase Storage ─────────────────────────────────────────────────────────
const String kArticleThumbnailPath = 'media/articles';

// ─── Firestore Collections ────────────────────────────────────────────────────
const String kArticlesCollection = 'articles';
const String kUsersCollection = 'users';
const String kGeoArticlesCollection = 'article_geo'; // location-tagged articles for heatmap + local news