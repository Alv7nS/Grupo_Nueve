import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../data/mock_data.dart';
import '../../models/misc_models.dart';
import '../../services/catalog_service.dart';
import '../../services/location_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/feedback.dart';
import '../../widgets/app_button.dart';
import '../../widgets/misc_widgets.dart';

/// Argumentos do ecrã de pontos de recolha.
class PointPickerArgs {
  /// Ponto já escolhido (fica marcado ao abrir).
  final CollectionPoint? selected;

  /// true: o ecrã serve para escolher um ponto (devolve-o ao fechar).
  /// false: só para consultar (aberto a partir do Perfil).
  final bool pickMode;

  const PointPickerArgs({this.selected, this.pickMode = true});
}

/// Pontos de recolha perto do utilizador (GPS): pesquisa por nome ou zona,
/// mapa com a posição atual e lista ordenada pela distância.
class CollectionPointPickerScreen extends StatefulWidget {
  final PointPickerArgs args;

  const CollectionPointPickerScreen({super.key, this.args = const PointPickerArgs()});

  @override
  State<CollectionPointPickerScreen> createState() => _CollectionPointPickerScreenState();
}

class _CollectionPointPickerScreenState extends State<CollectionPointPickerScreen> {
  static const _lisboa = LatLng(38.7223, -9.1393);

  final _map = MapController();
  final _search = TextEditingController();

  bool _mapReady = false;
  bool _locating = false;
  LatLng? _me;
  LocationException? _locationError;
  String _query = '';
  CollectionPoint? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.args.selected;
    _me = LocationService.lastPosition;
    _refreshPoints();
    _locate();
  }

  @override
  void dispose() {
    _search.dispose();
    _map.dispose();
    super.dispose();
  }

  /// Pontos atualizados do servidor (GET /pontos-recolha), se houver ligação.
  Future<void> _refreshPoints() async {
    try {
      await CatalogService.fetchCollectionPoints();
      if (mounted) setState(() {});
    } catch (_) {
      // sem servidor: usa os pontos já guardados na app
    }
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _locationError = null;
    });
    try {
      final me = await LocationService.currentPosition();
      if (!mounted) return;
      setState(() => _me = me);
      // Sem ponto escolhido: sugere o mais perto
      final nearest = _visible;
      if (widget.args.pickMode && _selected == null && nearest.isNotEmpty) {
        setState(() => _selected = nearest.first);
      }
      _fitMap();
    } on LocationException catch (e) {
      if (mounted) setState(() => _locationError = e);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  /// Texto sem acentos e em minúsculas, para a pesquisa («belem» encontra «Belém»).
  static String _plain(String s) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüçÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇ';
    const to = 'aaaaaeeeeiiiiooooouuuucaaaaaeeeeiiiiooooouuuuc';
    final b = StringBuffer();
    for (final ch in s.split('')) {
      final i = from.indexOf(ch);
      b.write(i >= 0 ? to[i] : ch);
    }
    return b.toString().toLowerCase();
  }

  /// Pontos que correspondem à pesquisa, do mais perto para o mais longe.
  List<CollectionPoint> get _visible {
    final q = _plain(_query.trim());
    final all = MockData.collectionPoints.where((p) {
      if (q.isEmpty) return true;
      return _plain('${p.name} ${p.address} ${p.postalCode}').contains(q);
    }).toList();
    final me = _me;
    return me == null ? all : LocationService.sortByDistance(me, all);
  }

  bool _isSelected(CollectionPoint p) =>
      _selected != null &&
      (p.id != null ? p.id == _selected!.id : p.name == _selected!.name);

  /// Mostra no mapa a posição atual e os pontos mais perto.
  void _fitMap() {
    if (!_mapReady) return;
    final pts = _visible;
    final coords = <LatLng>[
      if (_me != null) _me!,
      for (final p in pts.take(_me != null ? 3 : pts.length)) LatLng(p.lat, p.lng),
    ];
    if (coords.isEmpty) return;
    if (coords.length == 1) {
      _map.move(coords.first, 14);
      return;
    }
    _map.fitCamera(CameraFit.coordinates(
      coordinates: coords,
      padding: const EdgeInsets.all(48),
      maxZoom: 15,
    ));
  }

  void _select(CollectionPoint p) {
    setState(() => _selected = p);
    if (_mapReady) _map.move(LatLng(p.lat, p.lng), 15);
  }

  Future<void> _directions(CollectionPoint p) async {
    final ok = await LocationService.openDirections(p);
    if (!ok && mounted) showInfo(context, 'Não foi possível abrir o Google Maps.');
  }

  void _confirm() {
    final chosen = _selected;
    if (chosen == null) return;
    // devolve o ponto com a distância calculada (se houver GPS)
    final matches = _visible.where(_isSelected);
    final withDistance = matches.isEmpty ? chosen : matches.first;
    Navigator.pop(context, withDistance);
  }

  // --------------------------------------------------------------- ecrã

  Widget _locationBar() {
    final error = _locationError;
    if (_locating) {
      return const _StatusRow(
        icon: Icons.my_location,
        text: 'A obter a sua localização…',
        busy: true,
      );
    }
    if (error != null) {
      return _StatusRow(
        icon: Icons.location_disabled_outlined,
        text: error.message,
        color: AppColors.terracotta,
        actions: [
          TextButton(onPressed: _locate, child: const Text('Tentar de novo')),
          if (error.canOpenSettings)
            TextButton(
              onPressed: () => LocationService.openSettings(error.problem),
              child: const Text('Abrir definições'),
            ),
        ],
      );
    }
    if (_me != null) {
      return _StatusRow(
        icon: Icons.near_me_outlined,
        text: 'Ordenados do mais perto para o mais longe.',
        color: AppColors.green,
        actions: [TextButton(onPressed: _locate, child: const Text('Atualizar'))],
      );
    }
    return _StatusRow(
      icon: Icons.location_searching,
      text: 'Use o GPS para ver os pontos mais perto.',
      actions: [TextButton(onPressed: _locate, child: const Text('Usar localização'))],
    );
  }

  Widget _mapView(List<CollectionPoint> points) {
    return SizedBox(
      height: 230,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: _me ?? _lisboa,
                initialZoom: 11,
                minZoom: 5,
                maxZoom: 18,
                onMapReady: () {
                  _mapReady = true;
                  _fitMap();
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'pt.iade.nueve_reware',
                ),
                MarkerLayer(
                  markers: [
                    for (final p in points)
                      Marker(
                        point: LatLng(p.lat, p.lng),
                        width: 44,
                        height: 44,
                        alignment: Alignment.topCenter,
                        child: GestureDetector(
                          onTap: () => _select(p),
                          child: Icon(
                            Icons.location_on,
                            size: _isSelected(p) ? 44 : 34,
                            color: _isSelected(p) ? AppColors.green : AppColors.terracotta,
                          ),
                        ),
                      ),
                    if (_me != null)
                      Marker(
                        point: _me!,
                        width: 22,
                        height: 22,
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF2F80ED),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
                          ),
                        ),
                      ),
                  ],
                ),
                Align(
                  alignment: Alignment.bottomLeft,
                  child: Container(
                    margin: const EdgeInsets.all(6),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    color: const Color(0xCCFFFFFF),
                    child: const Text(
                      '© OpenStreetMap contributors',
                      style: TextStyle(fontSize: 10, color: AppColors.text),
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              right: 8,
              bottom: 8,
              child: FloatingActionButton.small(
                heroTag: 'centrar-gps',
                backgroundColor: Colors.white,
                foregroundColor: AppColors.green,
                tooltip: 'A minha localização',
                onPressed: _me == null ? _locate : _fitMap,
                child: const Icon(Icons.my_location),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pointCard(CollectionPoint p, bool hasGps) {
    final selected = _isSelected(p);
    return SelectableCard(
      selected: selected,
      onTap: () => _select(p),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(p.name, style: AppText.cardTitle)),
              if (hasGps)
                Text(
                  p.distance,
                  style: AppText.small.copyWith(fontWeight: FontWeight.w600),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text('${p.address} · ${p.postalCode}', style: AppText.body),
          Text(p.hours, style: AppText.small),
          if (selected) ...[
            const SizedBox(height: 6),
            Text(p.directions, style: AppText.small),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _directions(p),
                icon: const Icon(Icons.directions_outlined, size: 18),
                label: const Text('Como chegar (Google Maps)'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final points = _visible;
    final hasGps = _me != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.args.pickMode ? 'Escolher ponto de recolha' : 'Pontos de recolha'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Pesquisar por nome, rua, cidade ou código postal',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Limpar',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                          _fitMap();
                        },
                      ),
              ),
              onChanged: (v) {
                setState(() => _query = v);
                _fitMap();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
            child: _locationBar(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _mapView(points),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: points.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Nenhum ponto de recolha encontrado com essa pesquisa.',
                        style: AppText.bodyMuted,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    itemCount: points.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => _pointCard(points[i], hasGps),
                  ),
          ),
          if (widget.args.pickMode)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: AppButton(
                  label: _selected == null
                      ? 'Escolha um ponto de recolha'
                      : 'Entregar em ${_selected!.name.replaceFirst('Ponto de recolha · ', '')}',
                  icon: Icons.check,
                  onPressed: _selected == null ? null : _confirm,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Linha de estado do GPS (a localizar, erro, ordenado por distância).
class _StatusRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final bool busy;
  final List<Widget> actions;

  const _StatusRow({
    required this.icon,
    required this.text,
    this.color = AppColors.textMuted,
    this.busy = false,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (busy)
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: AppText.small.copyWith(color: color))),
          ],
        ),
        if (actions.isNotEmpty) Wrap(spacing: 4, children: actions),
      ],
    );
  }
}
