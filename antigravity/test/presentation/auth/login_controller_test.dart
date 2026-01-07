import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:antigravity/presentation/auth/login_controller.dart';
import 'package:antigravity/data/datasources/remote/auth_remote_data_source.dart';

class MockAuthRemoteDataSource implements AuthRemoteDataSource {
  @override
  Future<LoginResponse> login(String email, String password) async {
    return LoginResponse(token: 'token', email: email, name: 'name');
  }

  @override
  Future<void> forgotPassword(String email) async {}

  @override
  Future<LoginResponse> loginWithApple() async {
    throw UnimplementedError();
  }

  @override
  Future<LoginResponse> loginWithGoogle() async {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MockAuthRemoteDataSource mockAuthDataSource;
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockAuthDataSource = MockAuthRemoteDataSource();
    container = ProviderContainer(
      overrides: [
        authRemoteDataSourceProvider.overrideWithValue(mockAuthDataSource),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('login saves session when rememberMe is true', () async {
    final controller = container.read(loginControllerProvider.notifier);
    final result = await controller.login('email', 'password', rememberMe: true);
    print('Login result: $result');
    if (!result) {
      print('Login error: ${container.read(loginControllerProvider).error}');
    }

    final prefs = await SharedPreferences.getInstance();
    print('Is authenticated: ${prefs.getBool('is_authenticated')}');
    expect(prefs.getBool('is_authenticated'), true);
  });

  test('login does not save session when rememberMe is false', () async {
    final controller = container.read(loginControllerProvider.notifier);
    final result = await controller.login('email', 'password', rememberMe: false);
    print('Login result: $result');

    final prefs = await SharedPreferences.getInstance();
    print('Is authenticated: ${prefs.getBool('is_authenticated')}');
    expect(prefs.getBool('is_authenticated'), null);
  });
}
