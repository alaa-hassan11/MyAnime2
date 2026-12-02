
import 'package:dio/dio.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/api_client.dart';

class AnimePage {
  final List<Anime> animes;
  final String? nextUrl;
  final int totalCount;

  const AnimePage({
    required this.animes,
    required this.nextUrl,
    required this.totalCount,
  });
}

class AnimeService {
  static final Dio _dio = ApiClient.instance.dio;

  static const String _fields =
      'canonicalTitle,description,averageRating,posterImage,episodeCount';

  // Get anime and search
  static Future<AnimePage> getAllData({
    String? nextUrl,
    String? searchText,
  }) async {
    try {
      final response = await _dio.get(
        nextUrl ?? '/anime',
        queryParameters: nextUrl == null
            ? {
                'page[limit]': 20,
                'fields[anime]': _fields,
                if (searchText == null || searchText.trim().isEmpty)
                  'filter[status]': 'upcoming',
                if (searchText != null && searchText.trim().isNotEmpty)
                  'filter[text]': searchText.trim(),
              }
            : null,
      );

      final responseData = response.data;

      if (responseData is! Map ||
          responseData['data'] is! List) {
        throw const ApiException(
          'Invalid response from the server.',
        );
      }

      final List<Anime> animes = [];

      for (final item in responseData['data']) {
        try {
          if (item is Map) {
            animes.add(
              Anime.fromJson(
                Map<String, dynamic>.from(item),
              ),
            );
          }
        } catch (_) {
          continue;
        }
      }

      final links = responseData['links'];
      final meta = responseData['meta'];

      final next = links is Map
          ? links['next']?.toString()
          : null;

      final count = meta is Map && meta['count'] is num
          ? (meta['count'] as num).toInt()
          : 0;

      return AnimePage(
        animes: animes,
        nextUrl: next == null || next.isEmpty ? null : next,
        totalCount: count,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Failed to read data from the server.',
      );
    }
  }

  // Get all favourite anime in ONE API request
  static Future<List<Anime>> getFavourites(
    List<String> ids,
  ) async {
    if (ids.isEmpty) return [];

    try {
      final response = await _dio.get(
        '/anime',
        queryParameters: {
          'filter[id]': ids.join(','),
          'fields[anime]': _fields,
        },
      );

      final responseData = response.data;

      if (responseData is! Map ||
          responseData['data'] is! List) {
        throw const ApiException(
          'Invalid favourites response.',
        );
      }

      final List<Anime> animes = [];

      for (final item in responseData['data']) {
        try {
          if (item is Map) {
            animes.add(
              Anime.fromJson(
                Map<String, dynamic>.from(item),
              ),
            );
          }
        } catch (_) {
          continue;
        }
      }

      return animes;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Failed to load favourites.',
      );
    }
  }
}
