import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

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
import '../../widgets/info_row.dart';
import '../../widgets/notice_box.dart';

/// Caso de utilização 3: leitura do QR Code do doador no ponto de recolha.
///
/// 1. A câmara lê o QR Code (mobile_scanner) — ou o código é escrito à mão.
/// 2. GET /entregas/:codigo mostra a doação a que pertence.
/// 3. «Confirmar receção» → POST /entregas/validar: estado «Entregue» e
///    +120 pontos para o doador (procedimento sp_alterar_estado_doacao).
class AdminScannerScreen extends StatefulWidget {
  const AdminScannerScreen({super.key});

  @override
  State<AdminScannerScreen> createState() => _AdminScannerScreenState();
}

class _AdminScannerScreenState extends State<AdminScannerScreen> {
  MobileScannerController? _camera; // só existe enquanto a câmara está aberta
  String? _code;
  Donation? _scanned;
  bool _confirmed = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  void _startCamera() {
    if (!AuthService.isOnline) {
      _simulateScan();
      return;
    }
    setState(() {
      _camera = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        formats: const [BarcodeFormat.qrCode],
      );
      _scanned = null;
      _code = null;
      _confirmed = false;
      _error = null;
    });
  }

  Future<void> _stopCamera() async {
    final c = _camera;
    if (c == null) return;
    setState(() => _camera = null);
    await c.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_busy || capture.barcodes.isEmpty) return;
    final value = capture.barcodes.first.rawValue;
    if (value == null || value.isEmpty) return;
    _stopCamera();
    _lookup(value);
  }

  /// Consulta o código no servidor e mostra a doação.
  Future<void> _lookup(String raw) async {
    final code = raw.trim();
    setState(() {
      _busy = true;
      _code = code;
      _error = null;
      _scanned = null;
      _confirmed = false;
    });
    try {
      final d = await DonationService.lookupQr(code);
      if (!mounted) return;
      setState(() => _scanned = d);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _typeCode() async {
    await _stopCamera();
    if (!mounted) return;
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Introduzir código'),
        content: TextField(
          controller: controller,
          autocorrect: false,
          decoration: const InputDecoration(hintText: 'Código mostrado por baixo do QR Code'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text), child: const Text('Procurar')),
        ],
      ),
    );
    if (code != null && code.trim().isNotEmpty && mounted) {
      if (AuthService.isOnline) {
        _lookup(code);
      } else {
        _simulateScan();
      }
    }
  }

  Future<void> _confirmReception() async {
    final d = _scanned;
    if (d == null) return;
    if (!AuthService.isOnline) {
      _confirmDemo(d);
      return;
    }
    setState(() => _busy = true);
    try {
      final (delivered, points) = await DonationService.validateDelivery(_code ?? '');
      if (!mounted) return;
      setState(() {
        _scanned = delivered;
        _confirmed = true;
      });
      showInfo(context, '${delivered.id} marcado como «Entregue». +$points pontos para o doador.');
    } on ApiException catch (e) {
      if (mounted) showInfo(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // ---------------------------------------------------- modo demonstração

  void _simulateScan() {
    final approved = MockData.donations.where((d) => d.status == DonationStatus.approved);
    if (approved.isEmpty) {
      showInfo(context, 'Não há pedidos aprovados à espera de entrega.');
      return;
    }
    setState(() {
      _scanned = approved.first;
      _confirmed = false;
      _error = null;
    });
  }

  void _confirmDemo(Donation d) {
    MockData.updateDonation(d.copyWith(
      status: DonationStatus.delivered,
      statusMessage: 'Tecido recebido. Preparação em curso.',
    ));
    MockData.addPoints(d.donorEmail, 120, 'Entrega validada · ${d.id}');
    setState(() => _confirmed = true);
    showInfo(context, '${d.id} marcado como «Entregue». +120 pontos atribuídos ao doador.');
  }

  // ---------------------------------------------------------------- ecrã

  Widget _viewfinder() {
    final camera = _camera;
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF1B1F1D),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (camera != null)
              Positioned.fill(
                child: MobileScanner(
                  controller: camera,
                  onDetect: _onDetect,
                  errorBuilder: (context, error, child) => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Não foi possível abrir a câmara. Verifique a permissão '
                        'da câmara ou introduza o código à mão.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                ),
              )
            else
              Icon(
                _scanned == null ? Icons.qr_code_scanner : Icons.check_circle,
                size: 64,
                color: _scanned == null ? Colors.white54 : AppColors.greenLight,
              ),
            IgnorePointer(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 3),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            Positioned(
              bottom: 16,
              child: Text(
                camera != null
                    ? 'Aponte para o QR Code do doador'
                    : (AuthService.isOnline ? 'Câmara desligada' : 'Modo de demonstração'),
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = _scanned;
    final cameraOn = _camera != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        const Text(
          'Leia o QR Code apresentado pelo doador para validar a entrega.',
          style: AppText.bodyMuted,
        ),
        const SizedBox(height: 14),
        _viewfinder(),
        const SizedBox(height: 14),
        AppButton(
          label: cameraOn
              ? 'Fechar câmara'
              : (d == null ? 'Ler QR Code' : 'Ler outro código'),
          icon: cameraOn ? Icons.close : Icons.qr_code_scanner,
          onPressed: _busy
              ? null
              : () {
                  if (cameraOn) {
                    _stopCamera();
                  } else {
                    _startCamera();
                  }
                },
        ),
        const SizedBox(height: 8),
        AppButton.text(
          label: 'Introduzir o código à mão',
          expanded: true,
          onPressed: _busy ? null : _typeCode,
        ),
        const SizedBox(height: 12),
        if (_busy)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          NoticeBox(
            tone: NoticeTone.error,
            icon: Icons.error_outline,
            title: 'Código não aceite',
            message: _error!,
          )
        else if (d != null)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _confirmed
                      ? 'Entrega confirmada'
                      : (d.status == DonationStatus.approved ? 'Código válido' : 'Atenção'),
                  style: AppText.section.copyWith(
                    color: d.status == DonationStatus.approved || _confirmed
                        ? AppColors.green
                        : AppColors.error,
                  ),
                ),
                const SizedBox(height: 8),
                InfoRow(label: 'Pedido', value: d.id),
                InfoRow(label: 'Peça', value: d.garment),
                InfoRow(label: 'Doador', value: d.donorName),
                InfoRow(label: 'Estado', value: d.status.label),
                const SizedBox(height: 10),
                if (d.status == DonationStatus.approved && !_confirmed)
                  AppButton(
                    label: 'Confirmar receção da peça',
                    icon: Icons.inventory_2_outlined,
                    onPressed: _confirmReception,
                  )
                else
                  Text(
                    _confirmed || d.status == DonationStatus.delivered
                        ? 'Receção registada. Os pontos já foram atribuídos.'
                        : 'Esta doação ainda não foi aprovada; não pode ser recebida.',
                    style: AppText.small,
                  ),
              ],
            ),
          )
        else
          const NoticeBox(
            icon: Icons.info_outline,
            title: 'Como funciona',
            message: 'Depois da leitura, o servidor confirma que o código existe e '
                'pertence a uma doação aprovada. Ao confirmar a receção, o estado passa '
                'a «Entregue» e o doador recebe 120 pontos.',
          ),
      ],
    );
  }
}
