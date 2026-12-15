import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../models/donation.dart';
import '../../models/misc_models.dart';
import '../../routes/app_routes.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../services/donation_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/feedback.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/garment_placeholder.dart';
import '../../widgets/info_row.dart';
import '../../widgets/misc_widgets.dart';
import '../../widgets/notice_box.dart';
import '../../widgets/page_app_bar.dart';
import '../../widgets/photo_strip.dart';

/// Passo 2 do fluxo de doação: rever dados e submeter o pedido.
class ReviewDonationScreen extends StatefulWidget {
  final DonationDraft draft;

  const ReviewDonationScreen({super.key, required this.draft});

  @override
  State<ReviewDonationScreen> createState() => _ReviewDonationScreenState();
}

class _ReviewDonationScreenState extends State<ReviewDonationScreen> {
  bool _accepted = false;
  bool _sending = false;
  Donation? _created; // doação devolvida pelo servidor (ou guardada localmente)

  bool get _submitted => _created != null;

  /// Envia as fotografias (POST /doacoes/fotografias) e depois a doação
  /// (POST /doacoes). No modo de demonstração fica só na memória da app.
  Future<void> _submit() async {
    if (!AuthService.isOnline) {
      _saveDemo();
      return;
    }
    setState(() => _sending = true);
    try {
      final created = await DonationService.create(widget.draft);
      if (!mounted) return;
      setState(() => _created = created);
    } on ApiException catch (e) {
      if (!mounted) return;
      showInfo(
        context,
        e.isConnectionError
            ? '${e.message} Verifique a ligação e tente novamente.'
            : e.message,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _saveDemo() {
    final assets = [
      for (final p in widget.draft.photos)
        if (p.asset != null) p.asset!,
    ];
    final local = widget.draft.donation.copyWith(photos: assets);
    MockData.donations.insert(0, local);
    MockData.pendingReview.insert(0, local);
    MockData.notifyChanged();
    setState(() => _created = local);
  }

  /// Fotografias do rascunho (ainda no telemóvel).
  Widget _draftPhotos() {
    final photos = widget.draft.photos;
    return SizedBox(
      height: 110,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: photos.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) => SizedBox(
          width: 110,
          child: GestureDetector(
            onTap: () => PhotoStrip.openViewer(context, photos[i].asset ?? '', bytes: photos[i].bytes),
            child: GarmentPlaceholder(
              image: photos[i].asset,
              bytes: photos[i].bytes,
              caption: 'Foto ${i + 1}',
              height: 110,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _created ?? widget.draft.donation;

    return Scaffold(
      appBar: const PageAppBar(title: 'Rever e submeter'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const FlowStepLabel('Doação · 2 / 6 · Submeter'),
          const Text(
            'Confirme os dados antes de enviar o pedido à equipa Nuevé ReWare.',
            style: AppText.bodyMuted,
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.garment, style: AppText.section),
                const SizedBox(height: 12),
                if (_submitted && d.photos.isNotEmpty)
                  PhotoStrip(photos: d.photos, size: 110)
                else
                  _draftPhotos(),
                const SizedBox(height: 12),
                InfoRow(label: 'Categoria', value: d.category),
                InfoRow(label: 'Estado', value: d.condition),
                InfoRow(label: 'Tecido', value: '${d.fabric} · ${d.composition}'),
                InfoRow(label: 'Observações', value: d.notes),
                if (!_submitted)
                  AppButton.text(
                    label: 'Editar fotografias e detalhes',
                    onPressed: () => Navigator.pop(context),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (!_submitted) ...[
            CheckboxListTile(
              value: _accepted,
              onChanged: (v) => setState(() => _accepted = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.green,
              title: const Text(
                'Li os termos da doação e a política de privacidade. Confirmo que '
                'posso doar esta peça.',
                style: AppText.small,
              ),
            ),
            const SizedBox(height: 8),
            AppButton(
              label: _sending ? 'A enviar fotografias e dados…' : 'Confirmar submissão',
              onPressed: _accepted && !_sending ? _submit : null,
            ),
            const SizedBox(height: 10),
            const Text(
              'A submissão não garante aprovação. Aguarde as instruções antes de '
              'entregar ou enviar a peça.',
              style: AppText.small,
            ),
          ] else
            NoticeBox(
              tone: NoticeTone.success,
              icon: Icons.check_circle_outline,
              title: 'Doação submetida',
              message: 'Pedido ${d.id}. A equipa irá avaliar as fotografias e o tecido. '
                  'Receberá uma notificação com a decisão.',
              footer: AppButton.secondary(
                label: 'Ver acompanhamento',
                icon: Icons.arrow_forward,
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.donationTracking,
                  ModalRoute.withName(AppRoutes.shell),
                  arguments: d,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
