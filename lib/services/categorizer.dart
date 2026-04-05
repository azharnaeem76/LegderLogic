/// Dead-simple keyword-based categorizer.
/// No ML, no fancy NLP — just string matching that works.
class TransactionCategorizer {
  // keyword -> category
  static final Map<String, String> _keywordMap = {
    // Food & Dining
    'grocery': 'Food',
    'groceries': 'Food',
    'restaurant': 'Food',
    'cafe': 'Food',
    'coffee': 'Food',
    'starbucks': 'Food',
    'mcdonald': 'Food',
    'pizza': 'Food',
    'sushi': 'Food',
    'lunch': 'Food',
    'dinner': 'Food',
    'breakfast': 'Food',
    'doordash': 'Food',
    'uber eats': 'Food',
    'grubhub': 'Food',
    'chipotle': 'Food',
    'bakery': 'Food',
    'food': 'Food',

    // Transport
    'uber': 'Transport',
    'lyft': 'Transport',
    'gas': 'Transport',
    'fuel': 'Transport',
    'parking': 'Transport',
    'metro': 'Transport',
    'bus': 'Transport',
    'train': 'Transport',
    'airline': 'Transport',
    'flight': 'Transport',
    'taxi': 'Transport',
    'toll': 'Transport',

    // Shopping
    'amazon': 'Shopping',
    'target': 'Shopping',
    'walmart': 'Shopping',
    'ikea': 'Shopping',
    'clothes': 'Shopping',
    'shoes': 'Shopping',
    'electronics': 'Shopping',
    'mall': 'Shopping',
    'shop': 'Shopping',

    // Bills & Utilities
    'rent': 'Bills',
    'electric': 'Bills',
    'electricity': 'Bills',
    'water bill': 'Bills',
    'internet': 'Bills',
    'wifi': 'Bills',
    'phone bill': 'Bills',
    'insurance': 'Bills',
    'mortgage': 'Bills',
    'utility': 'Bills',

    // Entertainment
    'netflix': 'Entertainment',
    'spotify': 'Entertainment',
    'hulu': 'Entertainment',
    'disney': 'Entertainment',
    'movie': 'Entertainment',
    'cinema': 'Entertainment',
    'concert': 'Entertainment',
    'game': 'Entertainment',
    'steam': 'Entertainment',
    'youtube': 'Entertainment',
    'subscription': 'Entertainment',

    // Health
    'pharmacy': 'Health',
    'doctor': 'Health',
    'hospital': 'Health',
    'gym': 'Health',
    'dentist': 'Health',
    'medical': 'Health',
    'medicine': 'Health',
    'vitamin': 'Health',
    'therapy': 'Health',
    'fitness': 'Health',

    // Education
    'book': 'Education',
    'course': 'Education',
    'tuition': 'Education',
    'udemy': 'Education',
    'coursera': 'Education',
    'school': 'Education',
    'class': 'Education',
    'textbook': 'Education',
    'tutorial': 'Education',
  };

  /// Given a transaction title, guess the category.
  /// Returns null if nothing matches — let the user pick.
  static String? suggestCategory(String title) {
    final lower = title.toLowerCase().trim();

    // Try exact substring matches, longest keywords first
    // so "uber eats" matches Food before "uber" matches Transport
    final sortedKeys = _keywordMap.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));

    for (final keyword in sortedKeys) {
      if (lower.contains(keyword)) {
        return _keywordMap[keyword];
      }
    }

    return null;
  }
}
