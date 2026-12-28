
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/idea_model.dart';
import '../models/join_request_model.dart';
import '../models/project_model.dart';
import '../models/user_model.dart';
import 'session_service.dart';

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, [this.statusCode = 500]);

  @override
  String toString() => message;
}

/// REST client connecting Flutter to the existing
/// MERN Express + MongoDB backend.
class ApiService {
  String baseUrl;

  ApiService({String? baseUrl})
      : baseUrl = baseUrl ?? SessionService.defaultBaseUrl;

  // Common API request method
  Future<Map<String, dynamic>> _request(
    String path, {
    String method = 'GET',
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final client = http.Client();

    try {
      final uri = Uri.parse('$baseUrl$path');

      final request = http.Request(method, uri);

      request.headers['Content-Type'] =
          'application/json; charset=utf-8';

      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      if (body != null) {
        request.body = jsonEncode(body);
      }

      final streamedResponse = await client
          .send(request)
          .timeout(const Duration(seconds: 8));

      final response =
          await http.Response.fromStream(streamedResponse);

      final data = response.body.isNotEmpty
          ? jsonDecode(response.body)
          : <String, dynamic>{};

      final map = data is Map<String, dynamic>
          ? data
          : <String, dynamic>{};

      if (response.statusCode < 200 ||
          response.statusCode >= 300) {
        throw ApiException(
          (map['message'] ??
                  'Request failed (${response.statusCode})')
              .toString(),
          response.statusCode,
        );
      }

      return map;
    } on http.ClientException {
      throw ApiException(
        'Cannot reach backend at $baseUrl. '
        'Ensure the Express server is running.',
        503,
      );
    } on TimeoutException {
      throw ApiException(
        'Backend connection timed out. '
        'Check whether the server is running.',
        408,
      );
    } finally {
      client.close();
    }
  }

  // LOGIN
  Future<({String token, UserModel user})> login({
    required String email,
    required String password,
  }) async {
    final data = await _request(
      '/auth/login',
      method: 'POST',
      body: {
        'email': email,
        'password': password,
      },
    );

    return (
      token: data['token'].toString(),
      user: UserModel.fromJson(
        data['user'] as Map<String, dynamic>,
      ),
    );
  }

  // REGISTER
  Future<({String token, UserModel user})> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final data = await _request(
      '/auth/register',
      method: 'POST',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      },
    );

    return (
      token: data['token'].toString(),
      user: UserModel.fromJson(
        data['user'] as Map<String, dynamic>,
      ),
    );
  }

  // GET LOGGED-IN USER
  Future<UserModel> me(String token) async {
    final data = await _request(
      '/auth/me',
      token: token,
    );

    return UserModel.fromJson(
      data['user'] as Map<String, dynamic>,
    );
  }

  // GET ALL PROJECTS
  Future<List<ProjectModel>> getProjects(String token) async {
    final data = await _request(
      '/projects',
      token: token,
    );

    final list = data['projects'] as List<dynamic>? ?? [];

    return list
        .map((e) => ProjectModel.fromJson(
              e as Map<String, dynamic>,
            ))
        .toList();
  }

  // CREATE PROJECT
  Future<ProjectModel> createProject(
    String token, {
    required String title,
    required String description,
    required String category,
    required String type,
    required String icon,
    required String theme,
  }) async {
    final data = await _request(
      '/projects',
      method: 'POST',
      token: token,
      body: {
        'title': title,
        'description': description,
        'category': category,
        'type': type,
        'icon': icon,
        'theme': theme,
        'progress': 15,
      },
    );

    return ProjectModel.fromJson(
      data['project'] as Map<String, dynamic>,
    );
  }

  // GET PROJECT BY ID
  Future<ProjectModel> getProjectById(
    String token,
    String id,
  ) async {
    final data = await _request(
      '/projects/$id',
      token: token,
    );

    return ProjectModel.fromJson(
      data['project'] as Map<String, dynamic>,
    );
  }

  // SUBMIT JOIN REQUEST
  Future<void> submitJoinRequest(
    String token, {
    required String projectId,
    required String role,
    required String skills,
    required String message,
  }) async {
    await _request(
      '/join-requests',
      method: 'POST',
      token: token,
      body: {
        'projectId': projectId,
        'role': role,
        'skills': skills,
        'message': message,
      },
    );
  }

  // GET SENT JOIN REQUESTS
  Future<List<JoinRequestModel>> getSentJoinRequests(
    String token,
  ) async {
    final data = await _request(
      '/join-requests/sent',
      token: token,
    );

    final list = data['requests'] as List<dynamic>? ?? [];

    return list
        .map((e) => JoinRequestModel.fromJson(
              e as Map<String, dynamic>,
            ))
        .toList();
  }

  // GET RECEIVED JOIN REQUESTS
  Future<List<JoinRequestModel>> getReceivedJoinRequests(
    String token,
  ) async {
    final data = await _request(
      '/join-requests/received',
      token: token,
    );

    final list = data['requests'] as List<dynamic>? ?? [];

    return list
        .map((e) => JoinRequestModel.fromJson(
              e as Map<String, dynamic>,
            ))
        .toList();
  }

  // ACCEPT JOIN REQUEST
  Future<void> acceptJoinRequest(
    String token,
    String requestId,
  ) async {
    await _request(
      '/join-requests/$requestId/accept',
      method: 'PUT',
      token: token,
    );
  }

  // REJECT JOIN REQUEST
  Future<void> rejectJoinRequest(
    String token,
    String requestId,
  ) async {
    await _request(
      '/join-requests/$requestId/reject',
      method: 'PUT',
      token: token,
    );
  }

  // CANCEL JOIN REQUEST
  Future<void> cancelJoinRequest(
    String token,
    String requestId,
  ) async {
    await _request(
      '/join-requests/$requestId',
      method: 'DELETE',
      token: token,
    );
  }

  // GET IDEAS
  Future<List<IdeaModel>> getIdeas(String token) async {
    final data = await _request(
      '/ideas',
      token: token,
    );

    final list = data['ideas'] as List<dynamic>? ?? [];

    return list
        .map((e) => IdeaModel.fromJson(
              e as Map<String, dynamic>,
            ))
        .toList();
  }

  // CREATE IDEA
  Future<IdeaModel> createIdea(
    String token, {
    required String title,
    required String category,
    required String description,
  }) async {
    final data = await _request(
      '/ideas',
      method: 'POST',
      token: token,
      body: {
        'title': title,
        'category': category,
        'description': description,
      },
    );

    return IdeaModel.fromJson(
      data['idea'] as Map<String, dynamic>,
    );
  }

  // VOTE FOR IDEA
  Future<IdeaModel> voteIdea(
    String token,
    String ideaId,
  ) async {
    final data = await _request(
      '/ideas/$ideaId/vote',
      method: 'PUT',
      token: token,
    );

    return IdeaModel.fromJson(
      data['idea'] as Map<String, dynamic>,
    );
  }
}
