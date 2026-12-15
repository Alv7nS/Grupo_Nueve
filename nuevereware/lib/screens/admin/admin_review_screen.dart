import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../models/donation.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../services/donation_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/feedback.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/info_row.dart';
import '../../widgets/misc_widgets.dart';
import '../../widgets/notice_box.dart';
import '../../widgets/page_app_bar.dart';
import '../../widgets/photo_strip.dart';

/// Caso de utilização 2: triagem e validação da peça pelo gestor.
class AdminReviewScreen extends StatefulWidget {
  final Donation donation;

  const AdminReviewScreen({super.key, required this.donation});

  @override
  State<AdminReviewScreen> createState() => _AdminReviewScreenState();
}

class _AdminReviewScreenState extends State<AdminReviewScreen> {
  final Map<String, bool> _checks = {
    'Fotografias suficientes para avaliar': true,
    'Tecido com potencial de reutilização': true,
    'Danos localizados e aproveitáveis': false,
  };
  String _method = MockData.deliveryMethods.first;
  String _point = MockData.collectionPoints.first.name;
  late final TextEditingController _message = TextEditingController(
    text: 'Embale a peça e identifique o pedido ${widget.donation.id}. '
        'Apresente o QR Code no ponto de recolha.',
  );

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  bool _saving = false;

  /// Grava a decisão: PATCH /doacoes/:id/estado (online) ou só na app (demo).
  /// Ao aprovar, o servidor gera o QR Code único da entrega.
  Future<void> _finish(String message, DonationStatus newStatus, String statusMessage) async {
    if (!AuthService.isOnline) {
      MockData.pendingReview.removeWhere((d) => d.id == widget.donation.id);
      MockData.updateDonation(
        widget.donation.copyWith(status: newStatus, statusMessage: statusMessage),
      );
      showInfo(context, message);
      Navigator.pop(context);
      return;
    }
    setState(() => _saving = true);
    try {
      await DonationService.setStatus(widget.donation, newStatus, message: statusMessage);
      if (!mounted) return;
      showInfo(context, message);
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) showInfo(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _reject() async {
    const reasons = [
      'Tecido sem potencial de reaproveitamento',
      'Fotografias insuficientes',
      'Peça fora das categorias aceites',
    ];
    final reason = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Indicar motivo da recusa', style: AppText.section),
            ),
            for (final r in reasons)
              ListTile(
                leading: const Icon(Icons.block, color: AppColors.error),
                title: Text(r),
                onTap: () => Navigator.pop(ctx, r),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (reason != null && mounted) {
      _finish(
        'Pedido ${widget.donation.id} não aprovado: $reason.',
        DonationStatus.rejected,
        '$reason.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.donation;
    final keys = _checks.keys.toList();
    final pending = d.status == DonationStatus.inReview;

    return Scaffold(
      appBar: const PageAppBar(title: 'Avaliar pedido', showNotifications: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const FlowStepLabel('Gestão · Triagem manual'),
          Text('${d.id} · ${d.garment}', style: AppText.section),
          const SizedBox(height: 4),
          Text('Submetido a ${d.submittedAt} por ${d.donorName}', style: AppText.small),
          const SizedBox(height: 16),
          const Text('Fotografias recebidas', style: AppText.cardTitle),
          const SizedBox(height: 10),
          PhotoStrip(photos: d.photos, size: 130),
          const SizedBox(height: 6),
          const Text('Toque numa fotografia para ampliar e verificar os danos.',
              style: AppText.small),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Especificações do doador', style: AppText.cardTitle),
                const SizedBox(height: 6),
                InfoRow(label: 'Estado', value: d.condition),
                InfoRow(label: 'Tecido', value: d.composition),
                InfoRow(label: 'Danos', value: d.notes),
              ],
            ),
          ),
          if (!pending) ...[
            const SizedBox(height: 16),
            NoticeBox(
              tone: d.status == DonationStatus.rejected ? NoticeTone.error : NoticeTone.success,
              icon: Icons.info_outline,
              title: 'Pedido já avaliado · ${d.status.label}',
              message: d.statusMessage,
            ),
          ],
          if (pending) ...[
          const SizedBox(height: 20),
          const Text('Avaliação do potencial do tecido', style: AppText.section),
          const SizedBox(height: 4),
          for (final k in keys)
            CheckboxListTile(
              value: _checks[k],
              onChanged: (v) => setState(() => _checks[k] = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.green,
              dense: true,
              title: Text(k, style: AppText.body),
            ),
          const SizedBox(height: 8),
          const AppTextField(
            label: 'Nota da avaliação',
            hint: 'Ex.: tecido aproveitável no corpo da peça',
            maxLines: 2,
          ),
          const SizedBox(height: 20),
          const Text('Instruções a enviar ao doador', style: AppText.section),
          const SizedBox(height: 12),
          AppDropdown(
            label: 'Métodos autorizados',
            value: _method,
            items: MockData.deliveryMethods,
            onChanged: (v) => setState(() => _method = v),
          ),
          const SizedBox(height: 14),
          AppDropdown(
            label: 'Ponto / morada de receção',
            value: _point,
            items: MockData.collectionPoints.map((p) => p.name).toList(),
            onChanged: (v) => setState(() => _point = v),
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Mensagem de entrega',
            maxLines: 3,
            controller: _message,
          ),
          const SizedBox(height: 20),
          AppButton(
            label: _saving ? 'A gravar…' : 'Aprovar e enviar instruções',
            icon: Icons.check,
            onPressed: _saving
                ? null
                : () => _finish(
                      'Pedido ${d.id} aprovado. O doador já pode ver o QR Code de entrega.',
                      DonationStatus.approved,
                      _message.text.trim().isEmpty
                          ? 'Consulte as instruções de entrega.'
                          : _message.text.trim(),
                    ),
          ),
          const SizedBox(height: 10),
          AppButton.secondary(
            label: 'Pedir fotografias ou detalhes',
            onPressed: () => showSimulated(context, 'Pedido de mais informação'),
          ),
          const SizedBox(height: 4),
          Center(
            child: AppButton.text(
              label: 'Não aprovar · Indicar motivo',
              onPressed: _saving ? null : _reject,
            ),
          ),
          ],
        ],
      ),
    );
  }
}
