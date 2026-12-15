import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../models/donation.dart';
import '../../models/misc_models.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../services/donation_service.dart';
import '../../services/location_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/address_shipping_form.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/info_row.dart';
import '../../widgets/misc_widgets.dart';
import '../../widgets/notice_box.dart';
import '../../widgets/page_app_bar.dart';
import '../../widgets/segmented_tabs.dart';
import 'collection_point_picker_screen.dart';

/// Passo 4: doação aprovada — escolher forma de entrega.
class DonationApprovedScreen extends StatefulWidget {
  final Donation donation;

  const DonationApprovedScreen({super.key, required this.donation});

  @override
  State<DonationApprovedScreen> createState() => _DonationApprovedScreenState();
}

class _DonationApprovedScreenState extends State<DonationApprovedScreen> {
  int _method = 0; // 0 = ponto de recolha, 1 = correio
  CollectionPoint? _point; // ponto escolhido (por omissão: o mais perto, se houver GPS)
  bool _pointFromGps = false;
  ShippingResult? _mailShipping; // morada do doador + portes (envio por correio)

  @override
  void initState() {
    super.initState();
    if (MockData.collectionPoints.isNotEmpty) _point = MockData.collectionPoints.first;
    _suggestNearest();
  }

  /// Se a app já tiver autorização de localização, sugere o ponto mais perto
  /// (sem mostrar pedidos de permissão neste ecrã).
  Future<void> _suggestNearest() async {
    final me = await LocationService.positionIfAllowed();
    if (me == null || !mounted || MockData.collectionPoints.isEmpty) return;
    final sorted = LocationService.sortByDistance(me, MockData.collectionPoints);
    setState(() {
      _point = sorted.first;
      _pointFromGps = true;
    });
  }

  /// Abre o ecrã com GPS, pesquisa e mapa para escolher o ponto.
  Future<void> _choosePoint() async {
    final chosen = await Navigator.pushNamed(
      context,
      AppRoutes.collectionPoints,
      arguments: PointPickerArgs(selected: _point),
    );
    if (chosen is CollectionPoint && mounted) {
      setState(() {
        _point = chosen;
        _pointFromGps = chosen.distance != '—' && LocationService.lastPosition != null;
      });
    }
  }

  /// Guarda no servidor o ponto escolhido (o gestor fica a saber onde vai chegar).
  void _savePointOnServer() {
    final p = _point;
    if (_method != 0 || p?.id == null || !AuthService.isOnline) return;
    DonationService.choosePoint(widget.donation, p!).catchError((_) => widget.donation);
  }

  /// Segue para o QR Code: no ponto de recolha é mostrado ao operador;
  /// no envio por correio serve de guia (imprimir e pôr na embalagem).
  void _continue() {
    _savePointOnServer();
    Navigator.pushNamed(context, AppRoutes.deliveryQr, arguments: _args);
  }

  bool get _canContinue => _method == 0 ? _point != null : _mailShipping != null;

  String _eur(double v) => '${v.toStringAsFixed(2).replaceAll('.', ',')} €';

  DeliveryArgs get _args => DeliveryArgs(
        donation: widget.donation,
        point: _method == 0 ? (_point ?? MockData.warehouse) : MockData.warehouse,
        byMail: _method == 1,
        shipping: _method == 1 ? _mailShipping : null,
      );

  @override
  Widget build(BuildContext context) {
    final d = widget.donation;

    return Scaffold(
      appBar: const PageAppBar(title: 'Doação aprovada'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const FlowStepLabel('Doação · 4 / 6 · Preparar entrega'),
          NoticeBox(
            tone: NoticeTone.success,
            icon: Icons.check_circle_outline,
            title: 'O tecido pode ser aproveitado',
            message: 'Pedido ${d.id} · ${d.garment}. Aprovada pela equipa. '
                'Já pode preparar a entrega.',
          ),
          const SizedBox(height: 20),
          const Text('Como pretende entregar?', style: AppText.section),
          const SizedBox(height: 12),
          SegmentedTabs(
            options: const ['Ponto de recolha', 'Enviar por correio'],
            selectedIndex: _method,
            onChanged: (i) => setState(() {
              _method = i;
              _mailShipping = null;
            }),
          ),
          const SizedBox(height: 14),
          if (_method == 0) ...[
            Text(
              _pointFromGps ? 'Ponto de recolha mais perto de si' : 'Ponto de recolha',
              style: AppText.label,
            ),
            const SizedBox(height: 8),
            if (_point != null)
              SelectableCard(
                selected: true,
                onTap: _choosePoint,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(_point!.name, style: AppText.cardTitle)),
                        if (_pointFromGps) Text(_point!.distance, style: AppText.small),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(_point!.address, style: AppText.body),
                    Text(_point!.hours, style: AppText.small),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            AppButton.secondary(
              label: 'Procurar pontos perto de mim',
              icon: Icons.near_me_outlined,
              onPressed: _choosePoint,
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton.text(
                label: 'Ver localização no mapa',
                icon: Icons.map_outlined,
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.deliveryInstructions,
                  arguments: _args,
                ),
              ),
            ),
          ] else ...[
            AddressShippingForm(
              title: 'A sua morada',
              subtitle: 'De onde vai enviar a peça? Calculamos o valor do envio até '
                  'ao armazém Nuevé ReWare.',
              resultPrefix: 'Enviar a partir de',
              onChanged: (r) => setState(() => _mailShipping = r),
            ),
            if (_mailShipping != null) ...[
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.local_shipping_outlined, color: AppColors.green),
                        SizedBox(width: 10),
                        Text('Resumo do envio', style: AppText.cardTitle),
                      ],
                    ),
                    const SizedBox(height: 10),
                    InfoRow(label: 'Origem', value: _mailShipping!.fullAddress),
                    InfoRow(
                      label: 'Destino',
                      value: '${MockData.warehouse.name}\n'
                          '${MockData.warehouse.address}, ${MockData.warehouse.postalCode}',
                    ),
                    InfoRow(label: 'Referência', value: d.id),
                    InfoRow(
                      label: 'Frete',
                      value: '${_eur(_mailShipping!.quote.price)} · ${_mailShipping!.quote.eta}',
                    ),
                    const SizedBox(height: 6),
                    AppButton(
                      label: 'Concluir pedido de envio',
                      icon: Icons.check,
                      onPressed: _continue,
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'A seguir aparece o QR Code da doação: imprima-o (ou escreva a '
                      'referência) e coloque-o dentro da embalagem.',
                      style: AppText.small,
                    ),
                  ],
                ),
              ),
            ],
          ],
          const SizedBox(height: 20),
          const Text('Antes de sair de casa', style: AppText.section),
          const SizedBox(height: 12),
          ChecklistItem(
            title: 'Separe a peça aprovada',
            subtitle: 'Entregue apenas a peça indicada no pedido (${d.garment.toLowerCase()}).',
            done: true,
          ),
          ChecklistItem(
            title: 'Proteja a roupa numa embalagem',
            subtitle: 'Mantenha a referência ${d.id} visível.',
          ),
          ChecklistItem(
            title: _method == 0 ? 'Apresente o seu QR Code' : 'Inclua o QR Code impresso',
            subtitle: _method == 0
                ? 'O operador lê o código e confirma a receção.'
                : 'A equipa lê o código quando a encomenda chegar ao armazém.',
          ),
          const SizedBox(height: 6),
          AppButton(
            label: _method == 0 ? 'Apresentar QR Code de entrega' : 'Concluir pedido de envio',
            icon: _method == 0 ? Icons.qr_code_2 : Icons.check,
            onPressed: _canContinue ? _continue : null,
          ),
          if (!_canContinue) ...[
            const SizedBox(height: 6),
            Text(
              _method == 0
                  ? 'Escolha um ponto de recolha para continuar.'
                  : 'Indique a sua morada e calcule o frete para continuar.',
              style: AppText.small,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}