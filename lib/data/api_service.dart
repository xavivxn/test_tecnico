import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/post.dart';
import '../models/comment.dart';

class ApiService {
  // URL base de la API
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  
  // Endpoints
  static const String _postsEndpoint = '/posts';
  
  // Timeout para las peticiones
  static const Duration _timeout = Duration(seconds: 30);

  // Singleton pattern
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Cliente HTTP
  final http.Client _client = http.Client();

  // Headers comunes
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// Obtener todos los posts
  Future<List<Post>> getPosts() async {
    try {
      final url = Uri.parse('$_baseUrl$_postsEndpoint');
      
      final response = await _client
          .get(url, headers: _headers)
          .timeout(_timeout);

      return _handleResponse<List<Post>>(
        response,
        (data) => (data as List)
            .map((postJson) => Post.fromJson(postJson))
            .toList(),
      );
    } on SocketException {
      throw ApiException('Sin conexión a internet');
    } on http.ClientException {
      throw ApiException('Error de conexión');
    } catch (e) {
      throw ApiException('Error inesperado: $e');
    }
  }

  /// Obtener un post por ID
  Future<Post> getPostById(int id) async {
    try {
      final url = Uri.parse('$_baseUrl$_postsEndpoint/$id');
      
      final response = await _client
          .get(url, headers: _headers)
          .timeout(_timeout);

      return _handleResponse<Post>(
        response,
        (data) => Post.fromJson(data),
      );
    } on SocketException {
      throw ApiException('Sin conexión a internet');
    } on http.ClientException {
      throw ApiException('Error de conexión');
    } catch (e) {
      throw ApiException('Error inesperado: $e');
    }
  }

  /// Obtener comentarios de un post por ID
  Future<List<Comment>> getCommentsByPostId(int postId) async {
    try {
      final url = Uri.parse('$_baseUrl$_postsEndpoint/$postId/comments');
      
      final response = await _client
          .get(url, headers: _headers)
          .timeout(_timeout);

      return _handleResponse<List<Comment>>(
        response,
        (data) => (data as List)
            .map((commentJson) => Comment.fromJson(commentJson))
            .toList(),
      );
    } on SocketException {
      throw ApiException('Sin conexión a internet');
    } on http.ClientException {
      throw ApiException('Error de conexión');
    } catch (e) {
      throw ApiException('Error inesperado: $e');
    }
  }

  // /// Crear un nuevo post
  // Future<Post> createPost(Post post) async {
  //   try {
  //     final url = Uri.parse('$_baseUrl$_postsEndpoint');
      
  //     final response = await _client
  //         .post(
  //           url,
  //           headers: _headers,
  //           body: jsonEncode(post.toJson()),
  //         )
  //         .timeout(_timeout);

  //     return _handleResponse<Post>(
  //       response,
  //       (data) => Post.fromJson(data),
  //     );
  //   } on SocketException {
  //     throw ApiException('Sin conexión a internet');
  //   } on http.ClientException {
  //     throw ApiException('Error de conexión');
  //   } catch (e) {
  //     throw ApiException('Error inesperado: $e');
  //   }
  // }

  // /// Actualizar un post existente
  // Future<Post> updatePost(int id, Post post) async {
  //   try {
  //     final url = Uri.parse('$_baseUrl$_postsEndpoint/$id');
      
  //     final response = await _client
  //         .put(
  //           url,
  //           headers: _headers,
  //           body: jsonEncode(post.toJson()),
  //         )
  //         .timeout(_timeout);

  //     return _handleResponse<Post>(
  //       response,
  //       (data) => Post.fromJson(data),
  //     );
  //   } on SocketException {
  //     throw ApiException('Sin conexión a internet');
  //   } on http.ClientException {
  //     throw ApiException('Error de conexión');
  //   } catch (e) {
  //     throw ApiException('Error inesperado: $e');
  //   }
  // }

  // /// Eliminar un post
  // Future<bool> deletePost(int id) async {
  //   try {
  //     final url = Uri.parse('$_baseUrl$_postsEndpoint/$id');
      
  //     final response = await _client
  //         .delete(url, headers: _headers)
  //         .timeout(_timeout);

  //     return response.statusCode == 200;
  //   } on SocketException {
  //     throw ApiException('Sin conexión a internet');
  //   } on http.ClientException {
  //     throw ApiException('Error de conexión');
  //   } catch (e) {
  //     throw ApiException('Error inesperado: $e');
  //   }
  // }

  // // Obtener posts por usuario
  // Future<List<Post>> getPostsByUserId(int userId) async {
  //   try {
  //     final url = Uri.parse('$_baseUrl$_postsEndpoint?userId=$userId');
      
  //     final response = await _client
  //         .get(url, headers: _headers)
  //         .timeout(_timeout);

  //     return _handleResponse<List<Post>>(
  //       response,
  //       (data) => (data as List)
  //           .map((postJson) => Post.fromJson(postJson))
  //           .toList(),
  //     );
  //   } on SocketException {
  //     throw ApiException('Sin conexión a internet');
  //   } on http.ClientException {
  //     throw ApiException('Error de conexión');
  //   } catch (e) {
  //     throw ApiException('Error inesperado: $e');
  //   }
  // }

  // Manejo centralizado de respuestas HTTP
  T _handleResponse<T>(
    http.Response response,
    T Function(dynamic data) parser,
  ) {
    switch (response.statusCode) {
      case 200:
      case 201:
        try {
          final data = jsonDecode(response.body);
          return parser(data);
        } catch (e) {
          throw ApiException('Error al procesar respuesta: $e');
        }
      case 400:
        throw ApiException('Solicitud incorrecta');
      case 401:
        throw ApiException('No autorizado');
      case 403:
        throw ApiException('Acceso prohibido');
      case 404:
        throw ApiException('Recurso no encontrado');
      case 500:
        throw ApiException('Error interno del servidor');
      default:
        throw ApiException(
          'Error HTTP ${response.statusCode}: ${response.reasonPhrase}',
        );
    }
  }

  // Cerrar el cliente HTTP
  void dispose() {
    _client.close();
  }
}

// Excepción personalizada para errores de API
class ApiException implements Exception {
  final String message;
  
  const ApiException(this.message);
  
  @override
  String toString() => 'ApiException: $message';
}