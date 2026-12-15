import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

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
import '../../widgets/fake_qr_code.dart';
import '../../widgets/info_row.dart';
import '../../widgets/misc_widgets.dart';
import '../../widgets/notice_box.dart';
import '../../widgets/page_app_bar.dart';
import '../../widgets/status_badge.dart';

/// Passo 5: QR Code único a apresentar ao operador do ponto de recolha.
///
/// O código (UUID gerado pelo servidor quando a doação é aprovada) é lido
/// pelo gestor na app; o servidor marca a doação como «Entregue» e atribui
/// os pontos. O doador toca em «Atualizar estado» para ver a confirmação.
class DeliveryQrScreen extends StatefulWidget {
  final DeliveryArgs args;

  const DeliveryQrScreen({super.key, required this.args});

  @override
  State<DeliveryQrScreen> createState() => _DeliveryQrScreenState();
}

class _DeliveryQrScreenState extends State<DeliveryQrScreen> {
  late Donation _donation = widget.args.donation;
  bool _checking = false;

  DeliveryArgs get args => widget.args;

  @override
  void initState() {
    super.initState();
    // Se a doação veio sem código (lista antiga), pede a versão atual.
    if (AuthService.isOnline && _donation.qrCode == null) _refresh(silent: true);
  }

  Future<void> _refresh({bool silent = false}) async {
    if (!AuthService.isOnline) return;
    setState(() => _checking = true);
    try {
      final d = await DonationService.fetchOne(_donation);
      if (!mounted) return;
      setState(() => _donation = d);
      if (d.status == DonationStatus.delivered) {
        await AuthService.refreshMe();
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.deliveryConfirmed,
          ModalRoute.withName(AppRoutes.shell),
          arguments: d,
        );
      } else if (!silent) {
        showInfo(context, 'Ainda não foi validada. Mostre o código ao operador.');
      }
    } on ApiException catch (e) {
      if (mounted && !silent) showInfo(context, e.message);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  void _simulateDemo() {
    final donation = _donation;
    final delivered = MockData.updateDonation(donation.copyWith(
      status: DonationStatus.delivered,
      statusMessage: 'Tecido recebido. Preparação em curso.',
    ));
    MockData.addPoints(donation.donorEmail, 120, 'Entrega validada · ${donation.id}');
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.deliveryConfirmed,
      ModalRoute.withName(AppRoutes.shell),
      arguments: delivered,
    );
  }

  Widget _qr() {
    final code = _donation.qrCode;
    if (code == null || code.isEmpty) {
      // Modo de demonstração (ou código ainda a carregar)
      return FakeQrCode(data: 'NUEVE-${_donation.id}', size: 200);
    }
    return QrImageView(
      data: 'NUEVE:$code',
      size: 220,
      backgroundColor: Colors.white,
      eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.text),
      dataModuleStyle: const QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: AppColors.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final donation = _donation;
    final realCode = donation.qrCode != null && donation.qrCode!.isNotEmpty;
    return Scaffold(
      appBar: const PageAppBar(title: 'QR Code de entrega'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const FlowStepLabel('Doação · 5 / 6 · Validar no local'),
          const Text(
            'Apresente este código ao operador quando entregar a peça aprovada.',
            style: AppText.bodyMuted,
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              children: [
                const StatusBadge(
                  label: 'Aprovada · Aguarda entrega',
                  background: AppColors.green,
                  foreground: Colors.white,
                ),
                const SizedBox(height: 16),
                _qr(),
                const SizedBox(height: 12),
                Text(donation.id, style: AppText.title),
                const SizedBox(height: 4),
                if (realCode)
                  // Se a câmara do operador falhar, o código pode ser escrito à mão.
                  SelectableText(
                    donation.qrCode!,
                    textAlign: TextAlign.center,
                    style: AppText.small,
                  )
                else
                  Text(
                    AuthService.isOnline ? 'A carregar o código…' : 'Código de demonstração',
                    style: AppText.small,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                InfoRow(label: 'Peça', value: donation.garment),
                InfoRow(label: 'Doador', value: donation.donorName),
                InfoRow(
                  label: 'Entrega',
                  value: args.byMail ? 'Envio por correio' : args.point.name,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const NoticeBox(
            icon: Icons.qr_code_scanner,
            title: 'A confirmação é feita pelo operador',
            message: 'Este código é único por pedido. Após a leitura e validação, o '
                'estado passa a «Entregue» e os pontos são atribuídos. Não partilhe '
                'o código publicamente.',
          ),
          const SizedBox(height: 16),
          AppButton.secondary(
            label: 'Consultar instruções de entrega',
            icon: Icons.map_outlined,
            onPressed: () => Navigator.pushNamed(
              context,
              AppRoutes.deliveryInstructions,
              arguments: args.openedFromQr(),
            ),
          ),
          const SizedBox(height: 10),
          if (AuthService.isOnline)
            AppButton(
              label: _checking ? 'A verificar…' : 'Já entreguei · Atualizar estado',
              icon: Icons.refresh,
              onPressed: _checking ? null : () => _refresh(),
            )
          else
            AppButton.text(
              label: 'Simular leitura pelo operador (demo)',
              expanded: true,
              onPressed: _simulateDemo,
            ),
        ],
      ),
    );
  }
}
