import '../data/raw_input_store.dart';
import 'search_box.dart';
import 'semantic_search.dart';

/// A finished search: what was asked and what matched.
class SearchResults {
  const SearchResults({required this.query, required this.quotes});

  final SearchQuery query;
  final List<RawInput> quotes;
}

/// Runs a [SearchQuery] in the mode the user picked.
class SearchService {
  SearchService({required this.quotes, required this.semantic});

  final RawInputStore quotes;
  final SemanticSearch semantic;

  Future<SearchResults> run(SearchQuery query) async {
    final categoryId = query.category?.id;
    final found = switch (query.mode) {
      MatchMode.keyword => await quotes.keyword(
        query.text,
        categoryId: categoryId,
      ),
      MatchMode.meaning => await _meaning(query.text, categoryId),
    };
    return SearchResults(query: query, quotes: found);
  }

  Future<List<RawInput>> _meaning(String text, int? categoryId) async {
    // Nothing to embed: fall back to listing the category.
    if (text.isEmpty) return quotes.keyword('', categoryId: categoryId);
    return semantic.search(text, categoryId: categoryId);
  }
}
