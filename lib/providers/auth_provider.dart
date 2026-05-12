import 'package:flutter/foundation.dart';
import '../api/api_client.dart';
import '../api/auth_storage.dart';
import '../models/models.dart';

class AuthProvider extends ChangeNotifier {
  AppUser? user;
  bool loading = true;

  bool get isAuthed => user != null;
  bool get isAdmin {
    final role = user?.role.toLowerCase().trim() ?? '';
    return role == 'admin' || role.contains('admin');
  }

  Future<void> bootstrap() async {
    final t = await AuthStorage.token();
    final u = await AuthStorage.user();
    if (t != null && u != null) {
      user = AppUser.fromJson(u);
      try {
        final me = await ApiClient.get('/auth/me');
        if (me is Map<String, dynamic>) {
          user = AppUser.fromJson(me);
          await AuthStorage.save(t, me);
        }
      } catch (_) {}
    }
    loading = false;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final res = await ApiClient.post('/auth/login', {
      'email': email,
      'password': password,
    });
    await _consumeToken(res);
  }

  Future<void> register(Map<String, dynamic> data) async {
    final res = await ApiClient.post('/auth/register', data);
    await _consumeToken(res);
  }

  Future<void> _consumeToken(dynamic res) async {
    if (res is Map && res['token'] != null && res['user'] is Map) {
      final u = Map<String, dynamic>.from(res['user']);
      await AuthStorage.save(res['token'].toString(), u);
      user = AppUser.fromJson(u);
      notifyListeners();
    } else {
      throw Exception('Unexpected login response');
    }
  }

  Future<void> logout() async {
    await AuthStorage.clear();
    user = null;
    notifyListeners();
  }

  Future<void> refreshMe() async {
    try {
      final me = await ApiClient.get('/auth/me');
      if (me is Map<String, dynamic>) {
        user = AppUser.fromJson(me);
        final t = await AuthStorage.token();
        if (t != null) await AuthStorage.save(t, me);
        notifyListeners();
      }
    } catch (_) {}
  }
}
