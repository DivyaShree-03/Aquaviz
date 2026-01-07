import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/config/app_config.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

part 'auth_remote_data_source.g.dart';

class LoginResponse {
  final String token;
  final String email;
  final String name;

  LoginResponse({
    required this.token,
    required this.email,
    required this.name,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] ?? json['access_token'] ?? '',
      email: json['email'] ?? json['user']?['email'] ?? '',
      name: json['name'] ?? json['user']?['name'] ?? '',
    );
  }
}

abstract class AuthRemoteDataSource {
  Future<LoginResponse> login(String email, String password);
  Future<LoginResponse> loginWithGoogle();
  Future<LoginResponse> loginWithApple();
  Future<void> forgotPassword(String email);
  Future<void> logout();
}

@riverpod
AuthRemoteDataSource authRemoteDataSource(Ref ref) {
  final dio = ref.watch(dioProvider);
  return AuthRemoteDataSourceImpl(dio);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio _dio;

  AuthRemoteDataSourceImpl(this._dio);

  @override
  Future<LoginResponse> login(String email, String password) async {
    if (AppConfig.useMockData) {
      await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
      return LoginResponse(
        token: 'mock_token_123',
        email: email,
        name: 'Mock User',
      );
    }

    try {
      final response = await _dio.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data['data'] ?? response.data;
        return LoginResponse.fromJson(data);
      } else {
        throw Exception('Login failed: ${response.statusCode}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Invalid email or password');
      } else if (e.response?.statusCode == 403) {
        throw Exception('Access denied');
      } else {
        throw Exception('Network error: ${e.message}');
      }
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } on DioException {
      // Silent fail - logout should succeed locally even if API fails
    }
    await GoogleSignIn().signOut();
  }

  @override
  Future<LoginResponse> loginWithGoogle() async {
    final googleSignIn = GoogleSignIn(
      serverClientId:
          '939336430004-b6bt4inggtu3dvi28c5vbatpkq105pod.apps.googleusercontent.com',
    );

    try {
      // Force account selection by signing out first
      await googleSignIn.signOut();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        throw Exception('Google Sign-In aborted by user');
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // In a real app, you would send googleAuth.idToken to your backend
      // For now, we'll just return the user info from Google

      return LoginResponse(
        token: googleAuth.idToken ?? 'mock_google_token',
        email: googleUser.email,
        name: googleUser.displayName ?? 'Google User',
      );
    } catch (e) {
      throw Exception('Google Sign-In failed: $e');
    }
  }

  @override
  Future<LoginResponse> loginWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      // In a real app, you would send credential.identityToken and credential.authorizationCode to your backend
      // For now, we'll just return the user info from Apple

      return LoginResponse(
        token: credential.identityToken ?? 'mock_apple_token',
        email: credential.email ?? 'apple_user@example.com',
        name:
            '${credential.givenName ?? 'Apple'} ${credential.familyName ?? 'User'}',
      );
    } catch (e) {
      throw Exception('Apple Sign-In failed: $e');
      throw Exception('Apple Sign-In failed: $e');
    }
  }

  @override
  Future<void> forgotPassword(String email) async {
    if (AppConfig.useMockData) {
      await Future.delayed(const Duration(seconds: 1));
      return;
    }

    try {
      await _dio.post(
        '/auth/forgot-password',
        data: {'email': email},
      );
    } on DioException catch (e) {
      throw Exception('Failed to send reset email: ${e.message}');
    }
  }
}
