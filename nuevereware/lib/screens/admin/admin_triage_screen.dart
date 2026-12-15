import 'package:flutter/material.dart';

import '../../data/mock_data.dart';
import '../../models/donation.dart';
import '../../routes/app_routes.dart';
import '../../services/api_client.dart';
import '../../services/auth_service.dart';
import '../../services/donation_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/donation_card.dart';
import '../../widgets/notice_box.dart';
import '../../widgets/status_badge.dart';

/// Triagem: pedidos por avaliar (e aprovados à espera de entrega), lidos do
/// servidor com GET /doacoes?estado=... (só gestores).
class AdminTriageScreen extends StatefulWidget {
  const AdminTriageScreen({super.key});

  @override
  State<AdminTriageScreen> createState() => _AdminTriageScreenState();
}

class _AdminTriageScreenState extends State<AdminTriageScreen> {
  static const _filters = [
    ('em_avaliacao', 'Por avaliar'),
    ('aprovada', 'Aguardam entrega'),
    ('entregue', 'Entregues'),
  ];

  int _filter = 0;
  bool _loading = false;
  String? _error;
  List<Donation> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!AuthService.isOnline) {
      setState(() => _items = _demoItems());
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await DonationService.fetchForManager(estado: _filters[_filter].$1);
      if (!mounted) return;
      setState(() => _items = list);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Modo de demonstração: dados de exemplo guardados na app.
  List<Donation> _demoItems() {
    final status = [DonationStatus.inReview, DonationStatus.approved, DonationStatus.delivered][_filter];
    if (status == DonationStatus.inReview) return MockData.pendingReview;
    return MockData.donations.where((d) => d.status == status).toList();
  }

  Future<void> _open(Donation d) async {
    await Navigator.pushNamed(context, AppRoutes.adminReview, arguments: d);
    if (mounted) _load(); // a decisão pode ter mudado a lista
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            children: [
              const Expanded(child: Text('Pedidos de doação', style: AppText.section)),
              StatusBadge(label: '${_items.length} ${_filters[_filter].$2.toLowerCase()}'),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < _filters.length; i++)
                ChoiceChip(
                  label: Text(_filters[i].$2),
                  selected: _filter == i,
                  selectedColor: AppColors.terracottaLight,
                  onSelected: (_) {
                    setState(() => _filter = i);
                    _load();
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            NoticeBox(
              tone: NoticeTone.error,
              icon: Icons.cloud_off_outlined,
              title: 'Não foi possível carregar os pedidos',
              message: '$_error Puxe para baixo para tentar de novo.',
            )
          else if (_items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text('Sem pedidos nesta lista.', style: AppText.bodyMuted)),
            )
          else
            for (final d in _items) ...[
              DonationCard(donation: d, showDonor: true, onTap: () => _open(d)),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}
