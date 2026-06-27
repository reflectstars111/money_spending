import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/network/api_client.dart';

/// Auth state.
class AuthState {
  final bool isAuthenticated;
  final String? accessToken;
  final String? refreshToken;
  final int? userId;
  final String? username;

  const AuthState({
    this.isAuthenticated = false,
    this.accessToken,
    this.refreshToken,
    this.userId,
    this.username,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    String? accessToken,
    String? refreshToken,
    int? userId,
    String? username,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      userId: userId ?? this.userId,
      username: username ?? this.username,
    );
  }

  /// Get the user id for database operations.
  String get userIdStr => userId?.toString() ?? 'local_user';
}

/// Auth notifier — manages login state and token persistence.
class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _apiClient;

  AuthNotifier(this._apiClient) : super(const AuthState());

  /// Try to restore saved token from SharedPreferences.
  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    final refresh = prefs.getString('refresh_token');
    final userId = prefs.getInt('user_id');
    final username = prefs.getString('username');

    if (token != null) {
      _apiClient.setToken(token);
      state = AuthState(
        isAuthenticated: true,
        accessToken: token,
        refreshToken: refresh,
        userId: userId,
        username: username,
      );
    }
  }

  /// Login with username + password.
  Future<String?> login(String username, String password) async {
    try {
      final response = await _apiClient.login({
        'username': username,
        'password': password,
      });
      final data = response.data as Map<String, dynamic>;
      final user = data['user'] as Map<String, dynamic>;
      final token = data['access'] as String;
      final refresh = data['refresh'] as String;
      final uid = user['id'] as int;

      _apiClient.setToken(token);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', token);
      await prefs.setString('refresh_token', refresh);
      await prefs.setInt('user_id', uid);
      await prefs.setString('username', username);

      state = AuthState(
        isAuthenticated: true,
        accessToken: token,
        refreshToken: refresh,
        userId: uid,
        username: username,
      );
      return null; // success
    } catch (e) {
      return _extractError(e);
    }
  }

  /// Register a new user.
  Future<String?> register({
    required String username,
    String? phone,
    String? email,
    required String password,
  }) async {
    try {
      final response = await _apiClient.register({
        'username': username,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        'password': password,
      });
      final data = response.data as Map<String, dynamic>;
      final user = data['user'] as Map<String, dynamic>;
      final token = data['access'] as String;
      final refresh = data['refresh'] as String;
      final uid = user['id'] as int;

      _apiClient.setToken(token);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', token);
      await prefs.setString('refresh_token', refresh);
      await prefs.setInt('user_id', uid);
      await prefs.setString('username', username);

      state = AuthState(
        isAuthenticated: true,
        accessToken: token,
        refreshToken: refresh,
        userId: uid,
        username: username,
      );
      return null; // success
    } catch (e) {
      return _extractError(e);
    }
  }

  /// Logout — clear tokens.
  Future<void> logout() async {
    try {
      await _apiClient.logout({'refresh': state.refreshToken});
    } catch (_) {}
    _apiClient.setToken(null);

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    await prefs.remove('user_id');
    await prefs.remove('username');

    state = const AuthState();
  }

  String _extractError(Object e) {
    if (e.toString().contains('401')) return '用户名或密码错误';
    if (e.toString().contains('400')) return '请求格式有误';
    return '网络错误，请稍后重试';
  }
}

/// Provider for the ApiClient singleton.
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

/// Provider for auth state.
final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final api = ref.watch(apiClientProvider);
  return AuthNotifier(api);
});

/// Convenience provider for current user id.
final currentUserIdProvider = Provider<String>((ref) {
  final auth = ref.watch(authProvider);
  return auth.userIdStr;
});
