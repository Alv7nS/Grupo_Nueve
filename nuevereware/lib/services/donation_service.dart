import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/donation.dart';
import '../models/misc_models.dart';
import 'api_client.dart';
import 'auth_service.dart';

/// Pedidos de doação.
///  GET   /doacoes                 (doador: as suas | gestor: todas ou ?estado=)
///  GET   /doacoes/:id
///  POST  /doacoes/fotografias     (multipart, até 4 imagens)
///  POST  /doacoes
///  PATCH /doacoes/:id/ponto-recolha (doador: onde vai entregar)
///  PATCH /doacoes/:id/estado      (gestor)
///  GET   /entregas/:codigo        (gestor, consultar QR Code)
///  POST  /entregas/validar        (gestor, código do QR Code)
class DonationService {
  DonationService._();

  static void _requireOnline() {
    if (!AuthService.isOnline) {
      throw const ApiException('Modo de demonstração: sem ligação ao servidor.');
    }
  }

  /// Garante que a doação fica associada a quem tem sessão iniciada.
  static Donation _owned(Donation d) {
    final user = MockData.currentUser;
    return d.copyWith(
      donorEmail: d.donorEmail.isEmpty ? user.email : d.donorEmail,
      donorName: d.donorName.isEmpty ? user.name : d.donorName,
    );
  }

  /// Doações do utilizador atual (atualiza a cache e as notificações).
  static Future<List<Donation>> fetchMine() async {
    _requireOnline();
    final data = await ApiClient.get('/doacoes');
    final list = ApiClient.listFrom(data, 'doacoes').map(Donation.fromJson).map(_owned).toList();
    MockData.replaceMyDonations(list);
    MockData.setNotifications(MockData.currentUser.email, _notificationsFrom(list));
    return list;
  }

  /// Estado mais recente de uma doação.
  static Future<Donation> fetchOne(Donation d) async {
    _requireOnline();
    if (d.dbId == null) return d;
    final data = await ApiClient.get('/doacoes/${d.dbId}');
    final updated = _owned(Donation.fromJson(ApiClient.objectFrom(data, 'doacao')));
    MockData.updateDonation(updated);
    return updated;
  }

  /// Envia as fotografias reais e devolve os caminhos guardados no servidor.
  static Future<List<String>> uploadPhotos(List<DraftPhoto> photos) async {
    final real = photos.where((p) => p.isReal).toList();
    final urls = <String>[
      for (final p in photos)
        if (!p.isReal && p.asset != null) p.asset!,
    ];
    if (real.isEmpty) return urls;
    final data = await ApiClient.uploadImages(
      '/doacoes/fotografias',
      [for (final p in real) UploadImage(p.bytes!, p.filename)],
    );
    final uploaded = data is Map && data['fotografias'] is List
        ? (data['fotografias'] as List).map((e) => e.toString()).toList()
        : <String>[];
    return [...uploaded, ...urls];
  }

  /// Submete uma nova doação: primeiro as fotografias, depois os dados.
  static Future<Donation> create(DonationDraft draft) async {
    _requireOnline();
    final urls = await uploadPhotos(draft.photos);
    final body = draft.donation.copyWith(photos: urls).toCreateJson();
    final data = await ApiClient.post('/doacoes', body);
    final created = _owned(Donation.fromJson(ApiClient.objectFrom(data, 'doacao')));
    MockData.donations.insert(0, created);
    MockData.notifyChanged();
    return created;
  }

  /// Regista o ponto de recolha escolhido pelo doador
  /// (PATCH /doacoes/:id/ponto-recolha).
  static Future<Donation> choosePoint(Donation d, CollectionPoint point) async {
    _requireOnline();
    final data = await ApiClient.patch('/doacoes/${d.dbId}/ponto-recolha', {
      'ponto_recolha_id': point.id,
    });
    final updated = _owned(Donation.fromJson(ApiClient.objectFrom(data, 'doacao')));
    MockData.updateDonation(updated);
    return updated;
  }

  // ------------------------------------------------------------ gestor

  /// Doações para a área do gestor (por omissão: as que aguardam avaliação).
  static Future<List<Donation>> fetchForManager({String estado = 'em_avaliacao'}) async {
    _requireOnline();
    final data = await ApiClient.get('/doacoes', query: {'estado': estado});
    return ApiClient.listFrom(data, 'doacoes').map(Donation.fromJson).toList();
  }

  /// Aprovar, recusar ou marcar como entregue (devolve a doação atualizada).
  static Future<Donation> setStatus(Donation d, DonationStatus status, {String? message}) async {
    _requireOnline();
    final data = await ApiClient.patch('/doacoes/${d.dbId}/estado', {
      'estado': status.apiValue,
      if (message != null && message.trim().isNotEmpty) 'mensagem_estado': message.trim(),
    });
    final updated = Donation.fromJson(ApiClient.objectFrom(data, 'doacao'));
    MockData.updateDonation(updated);
    return updated;
  }

  /// Consulta a doação de um QR Code sem a alterar (GET /entregas/:codigo).
  static Future<Donation> lookupQr(String code) async {
    _requireOnline();
    final data = await ApiClient.get('/entregas/${Uri.encodeComponent(code.trim())}');
    return Donation.fromJson(ApiClient.objectFrom(data, 'doacao'));
  }

  /// Leitura do QR Code no ponto de recolha: marca como entregue e dá os pontos.
  /// Devolve a doação e os pontos atribuídos.
  static Future<(Donation, int)> validateDelivery(String code) async {
    _requireOnline();
    final data = await ApiClient.post('/entregas/validar', {'codigo': code});
    final donation = Donation.fromJson(ApiClient.objectFrom(data, 'doacao'));
    final points = data is Map && data['pontos_atribuidos'] is num
        ? (data['pontos_atribuidos'] as num).toInt()
        : 0;
    return (donation, points);
  }

  /// Só no modo de demonstração: as alterações ficam apenas na app.
  /// Online, as alterações são feitas pelo gestor no servidor.
  static Future<void> pushStatus(Donation d) async {
    if (!AuthService.isOnline || d.dbId == null) return;
    try {
      await setStatus(d, d.status, message: d.statusMessage);
    } on ApiException catch (e) {
      debugPrint('Falha ao atualizar estado de ${d.id}: $e');
    }
  }

  /// Notificações a partir do estado real das doações.
  static List<AppNotification> _notificationsFrom(List<Donation> list) {
    return [
      for (final d in list)
        AppNotification(
          title: switch (d.status) {
            DonationStatus.inReview => 'Pedido em avaliação',
            DonationStatus.approved => 'Doação aprovada',
            DonationStatus.rejected => 'Doação não aprovada',
            DonationStatus.delivered => 'Entrega confirmada',
          },
          body: '${d.garment} (${d.id}): ${d.statusMessage}',
          time: d.submittedAt,
          icon: switch (d.status) {
            DonationStatus.inReview => Icons.hourglass_top_outlined,
            DonationStatus.approved => Icons.verified_outlined,
            DonationStatus.rejected => Icons.info_outline,
            DonationStatus.delivered => Icons.stars_outlined,
          },
          unread: d.status == DonationStatus.approved,
          donationId: d.id,
        ),
    ];
  }
}
