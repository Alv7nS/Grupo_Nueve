// Configura as permissões nativas da app Nuevé ReWare (versão beta).
//
// Como usar (dentro da pasta nuevereware):
//   1. flutter create .            (cria as pastas android/ e ios/, se faltarem)
//   2. dart run tool/configurar_permissoes.dart
//
// O que faz:
//   Android (android/app/src/main/AndroidManifest.xml)
//     - INTERNET, CAMERA e localização (GPS dos pontos de recolha)
//     - <queries> para abrir o Google Maps / browser (url_launcher)
//     - usesCleartextTraffic="true": permite falar com o servidor por http://
//       na rede local (ex.: http://192.168.1.20:3000)
//   iOS (ios/Runner/Info.plist)
//     - NSCameraUsageDescription        (câmara: fotografias e leitura de QR)
//     - NSPhotoLibraryUsageDescription  (galeria)
//     - NSLocationWhenInUseUsageDescription (GPS: pontos de recolha perto)
//     - NSAppTransportSecurity / NSAllowsLocalNetworking (http na rede local)
//
// Pode ser executado várias vezes: não duplica nada.
import 'dart:io';

void main() {
  var ok = true;
  ok &= _android();
  ok &= _ios();
  stdout.writeln(ok
      ? '\nPronto. Agora: flutter pub get && flutter run'
      : '\nAlgumas plataformas não foram configuradas (ver mensagens acima).');
}

bool _android() {
  final file = File('android/app/src/main/AndroidManifest.xml');
  if (!file.existsSync()) {
    stdout.writeln('Android: ${file.path} não existe. Corra primeiro «flutter create .».');
    return false;
  }
  var xml = file.readAsStringSync();
  final original = xml;

  for (final permission in [
    'android.permission.INTERNET',
    'android.permission.CAMERA',
    'android.permission.ACCESS_FINE_LOCATION',
    'android.permission.ACCESS_COARSE_LOCATION',
  ]) {
    if (!xml.contains('"$permission"')) {
      xml = xml.replaceFirst(
        RegExp(r'<manifest[^>]*>'),
        '${RegExp(r'<manifest[^>]*>').firstMatch(xml)!.group(0)}\n'
        '    <uses-permission android:name="$permission"/>',
      );
    }
  }

  // Abrir links https (Google Maps) a partir da app — Android 11+
  const viewIntent = '<intent>\n'
      '            <action android:name="android.intent.action.VIEW"/>\n'
      '            <data android:scheme="https"/>\n'
      '        </intent>';
  if (!xml.contains('android:scheme="https"')) {
    if (xml.contains('<queries>')) {
      xml = xml.replaceFirst('<queries>', '<queries>\n        $viewIntent');
    } else {
      xml = xml.replaceFirst(
        '</manifest>',
        '    <queries>\n        $viewIntent\n    </queries>\n</manifest>',
      );
    }
  }

  if (!xml.contains('usesCleartextTraffic')) {
    xml = xml.replaceFirst('<application', '<application\n        android:usesCleartextTraffic="true"');
  }

  if (xml != original) {
    file.writeAsStringSync(xml);
    stdout.writeln('Android: permissões adicionadas em ${file.path}');
  } else {
    stdout.writeln('Android: já estava configurado.');
  }
  return true;
}

bool _ios() {
  final file = File('ios/Runner/Info.plist');
  if (!file.existsSync()) {
    stdout.writeln('iOS: ${file.path} não existe (normal se não usa Mac/iPhone).');
    return true;
  }
  var plist = file.readAsStringSync();
  final original = plist;

  final entries = <String, String>{
    'NSCameraUsageDescription':
        '<string>A câmara é usada para fotografar as peças a doar e para ler o QR Code de entrega.</string>',
    'NSPhotoLibraryUsageDescription':
        '<string>A galeria é usada para escolher fotografias das peças a doar.</string>',
    'NSLocationWhenInUseUsageDescription':
        '<string>A localização é usada para mostrar os pontos de recolha mais perto de si.</string>',
    'LSApplicationQueriesSchemes':
        '<array>\n\t\t<string>https</string>\n\t\t<string>comgooglemaps</string>\n\t</array>',
    'NSAppTransportSecurity':
        '<dict>\n\t\t<key>NSAllowsLocalNetworking</key>\n\t\t<true/>\n\t</dict>',
  };

  entries.forEach((key, value) {
    if (!plist.contains('<key>$key</key>')) {
      final end = plist.lastIndexOf('</dict>');
      plist = '${plist.substring(0, end)}\t<key>$key</key>\n\t$value\n${plist.substring(end)}';
    }
  });

  if (plist != original) {
    file.writeAsStringSync(plist);
    stdout.writeln('iOS: descrições de câmara/galeria/localização adicionadas em ${file.path}');
  } else {
    stdout.writeln('iOS: já estava configurado.');
  }
  return true;
}
