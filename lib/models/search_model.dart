import 'dart:convert';

class SearchResult {
  final String title;
  final String link;
  final String snippet;

  SearchResult({
    required this.title,
    required this.link,
    required this.snippet,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      title: json['title'] as String,
      link: json['link'] as String,
      snippet: json['snippet'] as String,
    );
  }
}

class CustomSearchResponse {
  final List<SearchResult> items;

  CustomSearchResponse({required this.items});

  factory CustomSearchResponse.fromJson(Map<String, dynamic> json) {
    var itemsJson = json['items'] as List;
    List<SearchResult> itemsList =
    itemsJson.map((item) => SearchResult.fromJson(item)).toList();

    return CustomSearchResponse(items: itemsList);
  }
}
