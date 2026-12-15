import '../data/mock_data.dart';
import '../models/misc_models.dart';
import '../utils/json_utils.dart';
import 'api_client.dart';
import 'auth_service.dart';

/// Saldo e histórico de pontos (GET /utilizadores/me/pontos).
class PointsService {
  PointsService._();

  /// Devolve (saldo, movimentos) do utilizador com sessão iniciada.
  static Future<(int, List<PointsEntry>)> fetchMine() async {
    if (!AuthService.isOnline) {
      throw const ApiException('Modo de demonstração: sem ligação ao servidor.');
    }
    final data = await ApiClient.get('/utilizadores/me/pontos');
    final balance = data is Map ? asInt(data['pontos']) : 0;
    final entries = ApiClient.listFrom(data, 'movimentos')
        .map((m) => PointsEntry(
              description: asString(m['descricao']),
              date: asDateLabel(m['data']),
              amount: asInt(m['quantidade']),
            ))
        .toList();
    MockData.setPointsHistory(MockData.currentUser.email, entries);
    return (balance, entries);
  }
}
