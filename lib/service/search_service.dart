import 'dart:convert';
import 'package:gozel/models/search_model.dart';
import 'package:http/http.dart' as http;

Future<CustomSearchResponse> fetchSearchResults(String query) async {
  final apiKey = 'AIzaSyCXIGhai4OJVnI18FBPd6HaxN-zcPc8KUE';
  final cx = '5089ce2dc1d9c40a2'; // Replace with your Custom Search Engine ID
  final url =
      'https://www.googleapis.com/customsearch/v1?q=$query&key=$apiKey&cx=$cx';

  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final jsonResponse = json.decode(response.body);
    return CustomSearchResponse.fromJson(jsonResponse);
  } else {
    throw Exception('Failed to load search results');
  }
}
