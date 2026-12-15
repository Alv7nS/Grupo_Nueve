import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../models/donation.dart';
import '../../models/misc_models.dart';
import '../../routes/app_routes.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../services/donation_service.dart';
import '../../theme/app_text.dart';
import '../../utils/feedback.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/info_row.dart';
import '../../widgets/misc_widgets.dart';
import '../../widgets/notice_box.dart';
import '../../widgets/page_app_bar.dart';
import '../../widgets/photo_strip.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/timeline_step.dart';

/// Passo 3: acompanhar um pedido em avaliação (ou ver o motivo da recusa).
class DonationTrackingScreen extends StatefulWidget {
  final Donation donation;

  const DonationTrackingScreen({super.key, required this.donation});

  @override
  State<DonationTrackingScreen> createState() => _DonationTrackingScreenState();
}

class _DonationTrackingScreenState extends State<DonationTrackingScreen> {
  late Donation donation = widget.donation;
  bool _checking = false;
  DateTime? _checkedAt;

  @override
  void initState() {
    super.initState();
    if (AuthService.isOnline) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refresh(silent: true));
    }
  }

  /// GET /doacoes/:id — se a equipa já aprovou, segue para as instruções.
  Future<void> _refresh({bool silent = false}) async {
    setState(() => _checking = true);
    try {
      final d = await DonationService.fetchOne(donation);
      if (!mounted) return;
      setState(() {
        donation = d;
        _checkedAt = DateTime.now();
      });
      if (d.status == DonationStatus.approved) {
        Navigator.pushReplacementNamed(context, AppRoutes.donationApproved, arguments: d);
      } else if (d.status == DonationStatus.delivered) {
        Navigator.pushReplacementNamed(context, AppRoutes.deliveryConfirmed, arguments: d);
      } else if (!silent && d.status == DonationStatus.inReview) {
        showInfo(context, 'O pedido continua em avaliação.');
      }
    } on ApiException catch (e) {
      if (mounted && !silent) showInfo(context, e.message);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  List<TimelineItem> get _steps {
    final rejected = donation.status == DonationStatus.rejected;
    return [
      const TimelineItem('Pedido submetido', 'Fotografias e detalhes recebidos.', TimelineState.done),
      TimelineItem(
        'Avaliação pela equipa',
        'Verificação do estado e do potencial do tecido.',
        rejected ? TimelineState.done : TimelineState.current,
      ),
      TimelineItem(
        rejected ? 'Decisão: não aprovada' : 'Decisão e instruções',
        rejected
            ? 'Consulte o motivo indicado pela equipa.'
            : 'Se aprovado, receberá orientações e um QR Code.',
        rejected ? TimelineState.current : TimelineState.pending,
      ),
      if (!rejected)
        const TimelineItem(
          'Entrega da peça',
          'Apenas após aprovação e validação no local.',
          TimelineState.pending,
        ),
    ];
  }

  /// Modo de demonstração: marca como aprovada só na app.
  Donation _approveDemo() {
    return MockData.updateDonation(donation.copyWith(
      status: DonationStatus.approved,
      statusMessage: 'Consulte as instruções de entrega.',
    ));
  }

  String get _lastUpdate {
    final t = _checkedAt;
    if (t == null) return 'Submetida: ${donation.submittedAt}';
    String two(int n) => n.toString().padLeft(2, '0');
    return 'Última atualização: hoje, ${two(t.hour)}:${two(t.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final rejected = donation.status == DonationStatus.rejected;

    return Scaffold(
      appBar: const PageAppBar(title: 'Acompanhar doação'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const FlowStepLabel('Doação · 3 / 6 · Aguardar avaliação'),
          Row(
            children: [
              Expanded(child: Text('Pedido ${donation.id}', style: AppText.cardTitle)),
              StatusBadge.donation(donation.status),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PhotoStrip(photos: donation.photos, size: 140),
                const SizedBox(height: 12),
                Text(donation.garment, style: AppText.section),
                const SizedBox(height: 6),
                InfoRow(label: 'Submetida', value: donation.submittedAt),
                InfoRow(label: 'Tecido / estado', value: '${donation.composition} · ${donation.condition}'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Estado do pedido', style: AppText.section),
          const SizedBox(height: 14),
          TimelineList(items: _steps),
          const SizedBox(height: 16),
          if (rejected)
            NoticeBox(
              tone: NoticeTone.error,
              icon: Icons.info_outline,
              title: 'Motivo da decisão',
              message: '${donation.statusMessage} Pode entregar a peça num contentor '
                  'têxtil convencional ou submeter outra peça.',
            )
          else
            const NoticeBox(
              icon: Icons.schedule_outlined,
              title: 'Ainda não precisa de entregar a peça',
              message: 'A avaliação é manual. Será notificado na aplicação quando '
                  'houver uma decisão. Não envie a peça nesta fase.',
            ),
          const SizedBox(height: 16),
          AppButton.secondary(
            label: 'Contactar a equipa',
            icon: Icons.chat_bubble_outline,
            onPressed: () => showSimulated(context, 'Contacto com a equipa'),
          ),
          if (AuthService.isOnline) ...[
            const SizedBox(height: 10),
            AppButton(
              label: _checking ? 'A verificar…' : 'Atualizar estado',
              icon: Icons.refresh,
              onPressed: _checking ? null : () => _refresh(),
            ),
          ] else if (!rejected) ...[
            const SizedBox(height: 10),
            // Modo de demonstração: permite percorrer o fluxo sem servidor.
            AppButton.text(
              label: 'Simular aprovação pela equipa (demo)',
              expanded: true,
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                AppRoutes.donationApproved,
                arguments: _approveDemo(),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(_lastUpdate, style: AppText.small),
        ],
      ),
    );
  }
}
