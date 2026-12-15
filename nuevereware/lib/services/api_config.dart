import 'package:flutter/foundation.dart';

/// Configuração da ligação ao servidor REST (Node.js + MySQL).
///
/// Endereço por defeito:
///  - Web / Windows / macOS: http://localhost:3000
///  - Emulador Android:      http://10.0.2.2:3000  (10.0.2.2 = o PC visto pelo emulador)
///  - Telemóvel físico: o IP do PC na mesma rede Wi-Fi, por exemplo
///    http://192.168.1.20:3000. Pode ser definido:
///      · na própria app (ecrã de entrada → ícone ⚙ «Servidor»), ou
///      · ao compilar: flutter run --dart-define=API_URL=http://192.168.1.20:3000
class ApiConfig {
  ApiConfig._();

  static const String _buildOverride = String.fromEnvironment('API_URL');

  /// Endereço escolhido na app (guardado no telemóvel pelo SessionStore).
  static String? customUrl;

  static String get defaultUrl {
    if (_buildOverride.isNotEmpty) return _buildOverride;
    if (kIsWeb) return 'http://localhost:3000';
    if (defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:3000';
    return 'http://localhost:3000';
  }

  static String get baseUrl {
    final url = (customUrl ?? '').trim();
    final chosen = url.isEmpty ? defaultUrl : url;
    return chosen.endsWith('/') ? chosen.substring(0, chosen.length - 1) : chosen;
  }

  /// Converte um caminho devolvido pela API (ex.: /uploads/foto.jpg)
  /// num endereço completo para mostrar a imagem.
  static String resolveUrl(String path) {
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    if (path.startsWith('/')) return '$baseUrl$path';
    return path;
  }

  /// Tempo máximo de espera por uma resposta.
  static const Duration timeout = Duration(seconds: 10);

  /// true = modo de demonstração: não contacta o servidor e usa os dados
  /// de exemplo (MockData). Só é ativado de propósito, no ecrã de entrada.
  static bool offlineMode = false;
}
