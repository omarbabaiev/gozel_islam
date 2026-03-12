import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../../../../../../../Constants.dart';
import '../models/channel_model.dart';
import '../models/video_model.dart';


class APIService {
  APIService._instantiate();

  static final APIService instance = APIService._instantiate();

  final String _baseUrl = 'www.googleapis.com';
  String _nextPageToken = '';

  Future<Channel> fetchChannel({required String channelId}) async {
    try {
      Map<String, String> parameters = {
        'part': 'snippet, contentDetails, statistics',
        'id': channelId,
        'key': "AIzaSyAXioAtk2rDzPJL2mLpvfq2mXKWb16TgJY",
      };
      Uri uri = Uri.https(
        _baseUrl,
        '/youtube/v3/channels',
        parameters,
      );
      Map<String, String> headers = {
        HttpHeaders.contentTypeHeader: 'application/json',
      };

      // Get Channel
      var response = await http.get(uri, headers: headers).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('YouTube kanalı yüklənərkən vaxt aşımı');
        },
      );
      
      if (response.statusCode == 200) {
        var decoded = json.decode(response.body);
        if (decoded['items'] == null || decoded['items'].isEmpty) {
          throw Exception('Kanal tapılmadı');
        }
        
        Map<String, dynamic> data = decoded['items'][0];
        Channel channel = Channel.fromMap(data);

        // Fetch first batch of videos from uploads playlist
        channel.videos = await fetchVideosFromPlaylist(
          playlistId: channel.uploadPlaylistId,
        );
        return channel;
      } else {
        throw json.decode(response.body)['error']['message'];
      }
    } catch (e) {
      print("fetchChannel error: $e");
      rethrow;
    }
  }

  Future<List<Video>> fetchVideosFromPlaylist({required String playlistId}) async {
    try {
      Map<String, String> parameters = {
        'part': 'snippet',
        'playlistId': playlistId,
        'maxResults': '30',
        'pageToken': _nextPageToken,
        'key': "AIzaSyAXioAtk2rDzPJL2mLpvfq2mXKWb16TgJY",
      };
      Uri uri = Uri.https(
        _baseUrl,
        '/youtube/v3/playlistItems',
        parameters,
      );
      Map<String, String> headers = {
        HttpHeaders.contentTypeHeader: 'application/json',
      };

      // Get Playlist Videos
      var response = await http.get(uri, headers: headers).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('YouTube videoları yüklənərkən vaxt aşımı');
        },
      );
      
      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        _nextPageToken = data['nextPageToken'] ?? '';
        List<dynamic> videosJson = data['items'] ?? [];

      // Fetch first eight videos from uploads playlist
      List<Video> videos = [];
      videosJson.forEach(
        (json) {
          if (json['snippet'] != null) {
            try {
              videos.add(Video.fromMap(json['snippet']));
            } catch (e) {
              print("Error parsing video: $e");
              // Skip invalid video entries
            }
          }
        },
      );
        return videos;
      } else {
        throw json.decode(response.body)['error']['message'];
      }
    } catch (e) {
      print("fetchVideosFromPlaylist error: $e");
      return []; // Hata durumunda boş liste döndür
    }
  }

}
class APIService2 {
  APIService2._instantiate();

  static final APIService2 instance = APIService2._instantiate();

  final String _baseUrl = 'www.googleapis.com';
  String _nextPageToken = '';

  Future<Channel> fetchChannel({required String channelId}) async {
    try {
      Map<String, String> parameters = {
        'part': 'snippet, contentDetails, statistics',
        'id': channelId,
        'key': "AIzaSyAXioAtk2rDzPJL2mLpvfq2mXKWb16TgJY",
      };
      Uri uri = Uri.https(
        _baseUrl,
        '/youtube/v3/channels',
        parameters,
      );
      Map<String, String> headers = {
        HttpHeaders.contentTypeHeader: 'application/json',
      };

      // Get Channel
      var response = await http.get(uri, headers: headers).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('YouTube kanalı yüklənərkən vaxt aşımı');
        },
      );
      
      if (response.statusCode == 200) {
        var decoded = json.decode(response.body);
        if (decoded['items'] == null || decoded['items'].isEmpty) {
          throw Exception('Kanal tapılmadı');
        }
        
        Map<String, dynamic> data = decoded['items'][0];
        Channel channel = Channel.fromMap(data);

        // Fetch first batch of videos from uploads playlist
        channel.videos = await fetchVideosFromPlaylist(
          playlistId: channel.uploadPlaylistId,
        );
        return channel;
      } else {
        throw json.decode(response.body)['error']['message'];
      }
    } catch (e) {
      print("fetchChannel error: $e");
      rethrow;
    }
  }

  Future<List<Video>> fetchVideosFromPlaylist({required String playlistId}) async {
    try {
      Map<String, String> parameters = {
        'part': 'snippet',
        'playlistId': playlistId,
        'maxResults': '1',
        'pageToken': _nextPageToken,
        'key': "AIzaSyAXioAtk2rDzPJL2mLpvfq2mXKWb16TgJY",
      };
      Uri uri = Uri.https(
        _baseUrl,
        '/youtube/v3/playlistItems',
        parameters,
      );
      Map<String, String> headers = {
        HttpHeaders.contentTypeHeader: 'application/json',
      };

      // Get Playlist Videos
      var response = await http.get(uri, headers: headers).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('YouTube videoları yüklənərkən vaxt aşımı');
        },
      );
      
      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        _nextPageToken = data['nextPageToken'] ?? '';
        List<dynamic> videosJson = data['items'] ?? [];

        // Fetch first eight videos from uploads playlist
        List<Video> videos = [];
        videosJson.forEach(
          (json) {
            if (json['snippet'] != null) {
              try {
                videos.add(Video.fromMap(json['snippet']));
              } catch (e) {
                print("Error parsing video: $e");
                // Skip invalid video entries
              }
            }
          },
        );
        return videos;
      } else {
        throw json.decode(response.body)['error']['message'];
      }
    } catch (e) {
      print("fetchVideosFromPlaylist error: $e");
      return []; // Hata durumunda boş liste döndür
    }
  }

}

