import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:typed_data';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  static const String _baseUrl = 'http://localhost:8000/api/v1';
  static const String _publicBaseUrl = 'http://localhost:8000';
  
  String? _token;

  void init() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Interceptor pour ajouter le token
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (_token != null) {
            options.headers['Authorization'] = 'Bearer $_token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          print('API Error: ${error.message}');
          if (error.response?.statusCode == 401) {
            // Token expiré, déconnecter l'utilisateur
            _clearToken();
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<void> setToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<void> _clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Get live pulse data
  Future<Response> getLivePulse() async {
    try {
      final response = await _dio.get('/live-pulse');
      return response;
    } catch (e) {
      throw Exception('Failed to get live pulse: $e');
    }
  }

  // Auth endpoints
  Future<Response> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      
      if (response.statusCode == 200) {
        final token = response.data['access_token'];
        await setToken(token);
      }
      
      return response;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> register(
    String email,
    String password,
    String fullName,
    String username, {
    String role = 'tourist',
    String? phone,
  }) async {
    try {
      final response = await _dio.post('/auth/register', data: {
        'email': email,
        'password': password,
        'full_name': fullName,
        'username': username,
        'role': role,
        if (phone != null) 'phone': phone,
      });
      
      if (response.statusCode == 201) {
        final token = response.data['access_token'];
        await setToken(token);
      }
      
      return response;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getCurrentUser() async {
    try {
      return await _dio.get('/auth/me');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> updateProfile({
    required String fullName,
    required String username,
    String? phone,
    Uint8List? avatarBytes,
    String? avatarFilename,
  }) async {
    try {
      final map = <String, dynamic>{
        'full_name': fullName,
        'username': username,
        if (phone != null) 'phone': phone,
      };
      if (avatarBytes != null && avatarBytes.isNotEmpty) {
        map['avatar'] = MultipartFile.fromBytes(
          avatarBytes,
          filename: avatarFilename ?? 'avatar.jpg',
        );
      }
      final formData = FormData.fromMap(map);
      return await _dio.put(
        '/auth/me',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (e) {
      // Ignorer l'erreur de logout
    } finally {
      await _clearToken();
    }
  }

  // Destinations endpoints
  Future<Response> getDestinations({
    int page = 1,
    int limit = 20,
    String? category,
    String? region,
    bool? featured,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': (page - 1) * limit,
        'limit': limit,
      };
      
      if (category != null) queryParams['category'] = category;
      if (region != null) queryParams['region'] = region;
      if (featured != null) queryParams['featured'] = featured;
      if (search != null) queryParams['search'] = search;

      return await _dio.get('/destinations', queryParameters: queryParams);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getDestination(int id) async {
    try {
      return await _dio.get('/destinations/$id');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getFeaturedDestinations({int limit = 10}) async {
    try {
      return await _dio.get('/destinations/featured', queryParameters: {'limit': limit});
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getMyFavoriteDestinations({int skip = 0, int limit = 100}) async {
    try {
      return await _dio.get('/destinations/favorites/me', queryParameters: {
        'skip': skip,
        'limit': limit,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> addDestinationToFavorites(int destinationId) async {
    try {
      return await _dio.post('/destinations/$destinationId/favorite');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> removeDestinationFromFavorites(int destinationId) async {
    try {
      return await _dio.delete('/destinations/$destinationId/favorite');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getNearbyDestinations(double lat, double lng, {double radius = 50, int limit = 20}) async {
    try {
      return await _dio.get('/destinations/nearby', queryParameters: {
        'lat': lat,
        'lng': lng,
        'radius_km': radius,
        'limit': limit,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> addReview(int destinationId, int rating, {String? comment}) async {
    try {
      return await _dio.post('/destinations/$destinationId/reviews', data: {
        'rating': rating,
        if (comment != null) 'comment': comment,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> markVisit(int destinationId) async {
    try {
      return await _dio.post('/destinations/$destinationId/visit');
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Oeuvres endpoints
  Future<Response> getOeuvres({int page = 1, int limit = 20, bool? forSale}) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': (page - 1) * limit,
        'limit': limit,
      };
      
      if (forSale != null) queryParams['for_sale'] = forSale;

      return await _dio.get('/oeuvres', queryParameters: queryParams);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getOeuvre(int id) async {
    try {
      return await _dio.get('/oeuvres/$id');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getOeuvresByArtisan(int artisanId, {int page = 1, int limit = 20}) async {
    try {
      return await _dio.get('/oeuvres/artisan/$artisanId', queryParameters: {
        'skip': (page - 1) * limit,
        'limit': limit,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> verifyOeuvre(int oeuvreId) async {
    try {
      return await _dio.post('/oeuvres/$oeuvreId/verify');
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Tokens endpoints
  Future<Response> getTokenBalance() async {
    try {
      return await _dio.get('/tokens/balance');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getTokenTransactions({int page = 1, int limit = 50}) async {
    try {
      return await _dio.get('/tokens/transactions', queryParameters: {
        'skip': (page - 1) * limit,
        'limit': limit,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getExploreArtisans() async {
    try {
      return await _dio.get('/artisans/map');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getVerificationPreview() async {
    try {
      return await _dio.get('/verification/preview');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> scanAndVerifyArtwork({
    required Uint8List imageBytes,
    required String filename,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          imageBytes,
          filename: filename,
        ),
      });
      return await _dio.post(
        '/verification/scan',
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getFeaturedOralStory() async {
    try {
      return await _dio.get('/oral-story/featured');
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> saveUserInterests(List<String> interests) async {
    try {
      return await _dio.post('/ai/interests', data: {
        'interests': interests,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getAiRecommendations({int limit = 10}) async {
    try {
      return await _dio.get('/ai/recommendations', queryParameters: {'limit': limit});
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getTrendingHiddenGems({int limit = 10}) async {
    try {
      return await _dio.get('/ai/trending-hidden-gems', queryParameters: {'limit': limit});
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> trackAiEvent({
    required String entityType,
    required int entityId,
    required String eventType,
    double score = 1.0,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      return await _dio.post('/ai/events', data: {
        'entity_type': entityType,
        'entity_id': entityId,
        'event_type': eventType,
        'score': score,
        if (metadata != null) 'metadata': metadata,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getAiStory(int destinationId, {String lang = 'fr'}) async {
    try {
      return await _dio.get('/ai/story/$destinationId', queryParameters: {'lang': lang});
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> getVoiceNote(int destinationId, {String lang = 'fr'}) async {
    try {
      return await _dio.get('/ai/voice-note/$destinationId', queryParameters: {'lang': lang});
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response> spendTokens(double amount, String description, {int? relatedEntityId}) async {
    try {
      return await _dio.post('/tokens/spend', data: {
        'amount': amount,
        'description': description,
        if (relatedEntityId != null) 'related_entity_id': relatedEntityId,
      });
    } catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
          return 'Connection timeout. Please check your internet connection.';
        case DioExceptionType.receiveTimeout:
          return 'Server timeout. Please try again later.';
        case DioExceptionType.badResponse:
          final data = error.response?.data;
          if (data is Map<String, dynamic>) {
            final detail = data['detail'] ?? data['error']?['detail'];
            return detail?.toString() ?? 'An error occurred';
          }
          return data?.toString() ?? 'An error occurred';
        case DioExceptionType.cancel:
          return 'Request was cancelled.';
        case DioExceptionType.unknown:
          return 'Network error. Please check your connection.';
        default:
          return 'An unexpected error occurred.';
      }
    }
    return 'An unexpected error occurred.';
  }

  static String resolvePublicUrl(String? rawUrl) {
    final cleaned = rawUrl?.trim() ?? '';
    if (cleaned.isEmpty) return '';
    if (cleaned.startsWith('http://') || cleaned.startsWith('https://')) return cleaned;
    if (cleaned.startsWith('/')) return '$_publicBaseUrl$cleaned';
    return '$_publicBaseUrl/$cleaned';
  }
}
