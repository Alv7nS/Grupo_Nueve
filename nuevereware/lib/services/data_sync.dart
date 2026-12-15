import 'api_client.dart';
import 'auth_service.dart';
import 'catalog_service.dart';
import 'donation_service.dart';

/// Carrega do servidor os dados principais ao entrar na app.
/// Devolve null se correu bem, ou uma mensagem de erro.
class DataSync {
  DataSync._();

  static Future<String?> refreshAll() async {
    if (!AuthService.isOnline) return null; // modo de demonstração

    final errors = <String>[];
    Future<void> attempt(Future<void> Function() task) async {
      try {
        await task();
      } on ApiException catch (e) {
        if (!errors.contains(e.message)) errors.add(e.message);
      }
    }

    await attempt(AuthService.refreshMe);
    await attempt(CatalogService.fetchProducts);
    await attempt(CatalogService.fetchCollectionPoints);
    await attempt(DonationService.fetchMine);

    return errors.isEmpty ? null : errors.first;
  }

  static Future<String?> refreshDonations() async {
    if (!AuthService.isOnline) return null;
    try {
      await DonationService.fetchMine();
      await AuthService.refreshMe();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  static Future<String?> refreshProducts() async {
    try {
      await CatalogService.fetchProducts();
      return null;
    } on ApiException catch (e) {
      return AuthService.isOnline ? e.message : null;
    }
  }
}
