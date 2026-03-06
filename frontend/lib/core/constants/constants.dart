// ─── NewsAPI ─────────────────────────────────────────────────────────────────
const String newsAPIBaseURL = 'https://newsapi.org/v2';
const String newsAPIKey = 'ff957763c54c44d8b00e5e082bc76cb0';
//const String newsAPIKey = '851639830b5a4945a166b84226b22677';
const String countryQuery = 'us';
const String categoryQuery = 'general';

// ─── OpenAI (ChatGPT) ─────────────────────────────────────────────────────────
const String openAiApiKey =
    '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'; // ← paste your key
const String openAiBaseUrl = 'https://api.openai.com/v1/chat/completions';
const String openAiModel =
    'gpt-4.1-nano'; // cheapest model, great for summarization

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
const String kGeoArticlesCollection =
    'article_geo'; // location-tagged articles for heatmap + local news
const String kSavedArticlesSubcollection = 'savedArticles';
const String kDraftsSubcollection = 'drafts';
