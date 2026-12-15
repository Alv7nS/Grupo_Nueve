import '../data/mock_data.dart';
import '../models/app_user.dart';
import '../utils/json_utils.dart';
import 'api_client.dart';
import 'api_config.dart';
import 'session_store.dart';

/// Sessão do utilizador: login, registo, restaurar sessão guardada e sair.
/// Endpoints: POST /auth/login, POST /utilizadores, GET /utilizadores/me.
class AuthService {
  AuthService._();

  static Future<AppUser> login(String email, String password) async {
    final data = await ApiClient.post('/auth/login', {
      'email': email.trim(),
      'password': password,
    });
    return _startSession(data);
  }

  static Future<AppUser> register(String name, String email, String password) async {
    final data = await ApiClient.post('/utilizadores', {
      'nome': name.trim(),
      'email': email.trim(),
      'password': password,
      'consentimento_rgpd': true,
    });
    return _startSession(data);
  }

  static Future<AppUser> _startSession(dynamic data) async {
    final user = AppUser.fromJson(ApiClient.objectFrom(data, 'utilizador'));
    final token = data is Map ? asString(data['token']) : '';
    if (token.isEmpty) {
      throw const ApiException('O servidor não devolveu a sessão (token).', 500);
    }
    ApiConfig.offlineMode = false;
    ApiClient.token = token;
    MockData.setSession(user);
    await SessionStore.save(token, user);
    return user;
  }

  /// Ao abrir a app: carrega o servidor escolhido e a sessão guardada.
  /// Devolve o utilizador, ou null se for preciso iniciar sessão.
  static Future<AppUser?> restore() async {
    ApiConfig.customUrl = await SessionStore.loadServer();
    final saved = await SessionStore.load();
    if (saved == null) return null;

    ApiClient.token = saved.$1;
    MockData.setSession(saved.$2);
    try {
      return await refreshMe();
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await logout(); // sessão expirada
        return null;
      }
      return saved.$2; // sem rede: usa os dados guardados
    }
  }

  /// Atualiza pontos e totais a partir do servidor.
  static Future<AppUser> refreshMe() async {
    final data = await ApiClient.get('/utilizadores/me');
    final user = AppUser.fromJson(ApiClient.objectFrom(data, 'utilizador'));
    MockData.setSession(user);
    final token = ApiClient.token;
    if (token != null) await SessionStore.save(token, user);
    return user;
  }

  /// Modo de demonstração (sem servidor): usa os dados de exemplo.
  /// Um e-mail com «gestor» abre a área do gestor.
  static AppUser startDemo(String email) {
    ApiConfig.offlineMode = true;
    ApiClient.token = null;
    if (email.toLowerCase().contains('gestor')) {
      MockData.setSession(MockData.manager);
    } else {
      MockData.login(email);
    }
    return MockData.currentUser;
  }

  static Future<void> logout() async {
    ApiClient.token = null;
    ApiConfig.offlineMode = false;
    await SessionStore.clear();
  }

  static bool get isOnline => !ApiConfig.offlineMode && ApiClient.token != null;
}
