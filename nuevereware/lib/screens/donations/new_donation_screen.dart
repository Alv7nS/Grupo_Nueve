import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/mock_data.dart';
import '../../models/donation.dart';
import '../../models/misc_models.dart';
import '../../routes/app_routes.dart';
import '../../services/auth_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../utils/feedback.dart';
import '../../widgets/app_button.dart';
import '../../widgets/form_fields.dart';
import '../../widgets/garment_placeholder.dart';
import '../../widgets/misc_widgets.dart';
import '../../widgets/page_app_bar.dart';
import '../../widgets/photo_strip.dart';
import '../../widgets/status_badge.dart';

/// Passo 1 do fluxo de doação: fotografias e descrição da peça.
///
/// As fotografias vêm da câmara ou da galeria do telemóvel (image_picker)
/// e são enviadas para o servidor no passo de revisão. No modo de
/// demonstração também se podem usar fotografias de exemplo.
class NewDonationScreen extends StatefulWidget {
  const NewDonationScreen({super.key});

  @override
  State<NewDonationScreen> createState() => _NewDonationScreenState();
}

class _NewDonationScreenState extends State<NewDonationScreen> {
  static const int _maxPhotos = 4;

  final List<DraftPhoto> _photos = [];
  final ImagePicker _picker = ImagePicker();
  bool _prefilled = false;

  String _category = MockData.categories.first;
  String _condition = MockData.conditions[2];
  String _fabric = MockData.fabrics.first;
  final _composition = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _composition.dispose();
    _notes.dispose();
    super.dispose();
  }

  int get _freeSlots => _maxPhotos - _photos.length;

  /// Câmara ou galeria do telemóvel. As imagens são reduzidas (1600 px,
  /// qualidade 80) para o envio ser rápido.
  Future<void> _pickReal(ImageSource source) async {
    if (_freeSlots <= 0) {
      showInfo(context, 'Máximo de $_maxPhotos fotografias por peça.');
      return;
    }
    try {
      final List<XFile> files;
      if (source == ImageSource.camera) {
        final shot = await _picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 80,
        );
        files = shot == null ? [] : [shot];
      } else {
        files = await _picker.pickMultiImage(
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 80,
        );
      }
      if (files.isEmpty || !mounted) return;

      final accepted = files.take(_freeSlots).toList();
      final added = <DraftPhoto>[];
      for (final f in accepted) {
        final bytes = await f.readAsBytes();
        final name = f.name.isNotEmpty ? f.name : 'foto_${DateTime.now().millisecondsSinceEpoch}.jpg';
        added.add(DraftPhoto.fromBytes(bytes, name, 'Foto ${_photos.length + added.length + 1}'));
      }
      if (!mounted) return;
      setState(() => _photos.addAll(added));
      if (files.length > accepted.length) {
        showInfo(context, 'Só foram adicionadas ${accepted.length} (máximo $_maxPhotos).');
      }
    } catch (e) {
      if (!mounted) return;
      showInfo(
        context,
        source == ImageSource.camera
            ? 'Não foi possível abrir a câmara. Verifique as permissões da app.'
            : 'Não foi possível abrir a galeria. Verifique as permissões da app.',
      );
    }
  }

  /// Escolher a origem: câmara, galeria ou (modo demonstração) exemplos.
  Future<void> _choosePhotoSource() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.cream,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tirar fotografia'),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Escolher da galeria'),
              subtitle: Text('Até $_freeSlots imagens'),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            if (!AuthService.isOnline)
              ListTile(
                leading: const Icon(Icons.collections_outlined),
                title: const Text('Fotografias de exemplo'),
                subtitle: const Text('Modo de demonstração'),
                onTap: () => Navigator.pop(ctx, 'samples'),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'camera':
        await _pickReal(ImageSource.camera);
      case 'gallery':
        await _pickReal(ImageSource.gallery);
      case 'samples':
        await _openSamples();
    }
  }

  void _addSample(SamplePhoto photo) {
    if (_freeSlots <= 0) {
      showInfo(context, 'Máximo de $_maxPhotos fotografias por peça.');
      return;
    }
    if (_photos.any((p) => p.asset == photo.asset)) {
      showInfo(context, 'Essa fotografia já foi adicionada.');
      return;
    }
    setState(() {
      _photos.add(DraftPhoto.fromAsset(photo.asset, photo.label));
      // Pré-preenchimento a partir da primeira fotografia «principal».
      if (!_prefilled && photo.category != null) {
        _prefilled = true;
        _category = photo.category!;
        _condition = photo.condition ?? _condition;
        _fabric = photo.fabric ?? _fabric;
        _composition.text = photo.composition ?? '';
        _notes.text = photo.notes ?? '';
      } else if (_composition.text.isEmpty && photo.composition != null) {
        _composition.text = photo.composition!;
      }
    });
  }

  Future<void> _openSamples() async {
    final picked = await showModalBottomSheet<SamplePhoto>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.cream,
      builder: (ctx) => const _SampleGallerySheet(),
    );
    if (picked != null && mounted) {
      _addSample(picked);
    }
  }

  void _continue() {
    if (_photos.isEmpty) {
      showInfo(context, 'Adicione pelo menos uma fotografia da peça.');
      return;
    }
    final draft = Donation(
      id: MockData.nextDonationId(),
      garment: '$_category de ${_fabric.toLowerCase()}',
      category: _category,
      condition: _condition,
      fabric: _fabric,
      composition: _composition.text.trim().isEmpty ? 'Não indicada' : _composition.text.trim(),
      notes: _notes.text.trim().isEmpty ? 'Sem observações.' : _notes.text.trim(),
      submittedAt: 'Hoje',
      donorName: MockData.currentUser.name,
      donorEmail: MockData.currentUser.email,
      status: DonationStatus.inReview,
      statusMessage: 'A equipa está a analisar as fotografias.',
      photos: const [],
    );
    Navigator.pushNamed(
      context,
      AppRoutes.reviewDonation,
      arguments: DonationDraft(draft, List.of(_photos)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const PageAppBar(title: 'Nova doação'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const FlowStepLabel('Doação · 1 / 6 · Preparar'),
          const Text(
            'Mostre a peça e descreva o tecido. A avaliação é feita pela nossa equipa.',
            style: AppText.bodyMuted,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(child: Text('Fotografias da peça', style: AppText.section)),
              StatusBadge(label: '${_photos.length} / $_maxPhotos adicionadas'),
            ],
          ),
          const SizedBox(height: 12),
          if (_photos.isEmpty)
            InkWell(
              onTap: _choosePhotoSource,
              borderRadius: BorderRadius.circular(12),
              child: const GarmentPlaceholder(
                icon: Icons.add_a_photo_outlined,
                caption: 'Ainda sem fotografias.\nToque para tirar a primeira.',
                height: 150,
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _photos.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
              ),
              itemBuilder: (context, i) => GestureDetector(
                onTap: () => PhotoStrip.openViewer(
                  context,
                  _photos[i].asset ?? '',
                  bytes: _photos[i].bytes,
                ),
                child: GarmentPlaceholder(
                  image: _photos[i].asset,
                  bytes: _photos[i].bytes,
                  caption: _photos[i].label,
                  height: double.infinity,
                  onRemove: () => setState(() => _photos.removeAt(i)),
                ),
              ),
            ),
          const SizedBox(height: 12),
          AppButton.secondary(
            label: 'Tirar ou adicionar fotografias',
            icon: Icons.photo_camera_outlined,
            onPressed: _choosePhotoSource,
          ),
          const SizedBox(height: 8),
          const Text(
            'Inclua frente, verso, etiqueta e eventuais danos (rasgos, manchas, '
            'desgaste). Evite pessoas ou dados pessoais nas imagens.',
            style: AppText.small,
          ),
          const SizedBox(height: 20),
          AppDropdown(
            label: 'Peça / categoria *',
            value: _category,
            items: MockData.categories,
            onChanged: (v) => setState(() => _category = v),
          ),
          const SizedBox(height: 16),
          AppDropdown(
            label: 'Estado da peça *',
            value: _condition,
            items: MockData.conditions,
            onChanged: (v) => setState(() => _condition = v),
          ),
          const SizedBox(height: 16),
          AppDropdown(
            label: 'Tipo de tecido *',
            value: _fabric,
            items: MockData.fabrics,
            onChanged: (v) => setState(() => _fabric = v),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Composição indicada na etiqueta',
            hint: 'Ex.: 100% algodão',
            controller: _composition,
          ),
          const SizedBox(height: 6),
          const Text('Não sabe a composição? Selecione «Não sei» no tipo de tecido.',
              style: AppText.small),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Danos e observações',
            hint: 'Descreva rasgos, manchas ou desgaste',
            controller: _notes,
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          const Text(
            '* Campos obrigatórios. As fotografias são enviadas para a equipa '
            'Nuevé apenas para avaliar a peça.',
            style: AppText.small,
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Continuar para revisão',
            icon: Icons.arrow_forward,
            onPressed: _continue,
          ),
        ],
      ),
    );
  }
}

/// Folha inferior que simula a câmara/galeria do telemóvel.
class _SampleGallerySheet extends StatelessWidget {
  const _SampleGallerySheet();

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.75;
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Fotografias de exemplo', style: AppText.section),
            const SizedBox(height: 4),
            const Text(
              'Modo de demonstração: escolha uma fotografia de exemplo.',
              style: AppText.small,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: GridView.builder(
                itemCount: MockData.samplePhotos.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                ),
                itemBuilder: (context, i) {
                  final photo = MockData.samplePhotos[i];
                  return InkWell(
                    onTap: () => Navigator.pop(context, photo),
                    borderRadius: BorderRadius.circular(12),
                    child: GarmentPlaceholder(
                      image: photo.asset,
                      caption: photo.label,
                      height: double.infinity,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
