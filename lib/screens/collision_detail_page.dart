import 'package:flutter/material.dart';

import '../data/notebook_store.dart';
import '../models/collision.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_buttons.dart';
import '../widgets/common.dart';
import '../widgets/detector_view.dart';
import '../widgets/notebook_dialogs.dart';

class CollisionDetailPage extends StatelessWidget {
  final Collision collision;

  const CollisionDetailPage({super.key, required this.collision});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isPhoneLandscape(context)
          ? _buildLandscape(context)
          : _buildPortrait(context),
    );
  }

  Widget _buildPortrait(BuildContext context) {
    return PageBody(
      children: [
        const BackHeader(title: 'Collisions'),
        const SizedBox(height: 8),
        _buildTitle(),
        const SizedBox(height: 12),
        _buildDetectorCard(
          context,
          // Width / height of the drawing.
          1.22,
        ),
        const SizedBox(height: 10),
        _buildMuonCards(context),
        const SizedBox(height: 10),
        _buildSaveButton(),
      ],
    );
  }

  Widget _buildLandscape(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
        child: Column(
          children: [
            const Row(
              children: [
                Expanded(child: BackHeader(title: 'Collisions')),
                Eyebrow('Collision detail'),
              ],
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 56, child: _buildDetectorCard(context, null)),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 44,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildTitle(compact: true),
                          const SizedBox(height: 10),
                          _buildMuonCards(context),
                          const SizedBox(height: 10),
                          _buildSaveButton(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle({bool compact = false}) {
    final charge = collision.isOppositeCharge ? 'Opposite' : 'Same';
    return PageTitle(
      eyebrow: 'Run ${collision.run} · Event ${collision.event}',
      title: formatMass(collision.mass),
      subtitle: 'Dimuon mass · $charge charge',
      compact: compact,
    );
  }

  // In portrait the drawing has a fixed shape. In landscape ratio is null and
  // it fills the height of the card.
  Widget _buildDetectorCard(BuildContext context, double? ratio) {
    final colors = AppColors.of(context);
    final drawing = CustomPaint(
      painter: DetectorPainter(collision: collision, colors: colors),
      child: const SizedBox.expand(),
    );

    return AppCard(
      radius: AppRadius.largeCard,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('Detector view', style: AppText.cardTitle)),
              const AppBadge('TRANSVERSE'),
            ],
          ),
          const SizedBox(height: 8),
          if (ratio == null)
            Expanded(child: drawing)
          else
            AspectRatio(aspectRatio: ratio, child: drawing),
          const SizedBox(height: 8),
          Text(
            'Schematic: real tracks curve',
            style: AppText.caption.copyWith(color: colors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildMuonCards(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildMuonCard(context, 'Muon 1', collision.muon1)),
          const SizedBox(width: 9),
          Expanded(child: _buildMuonCard(context, 'Muon 2', collision.muon2)),
        ],
      ),
    );
  }

  Widget _buildMuonCard(BuildContext context, String title, Muon muon) {
    final colors = AppColors.of(context);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(11, 11, 11, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppText.label)),
              ChargeBadge(muon.charge),
            ],
          ),
          const SizedBox(height: 4),
          _buildValue(
            colors,
            'Energy',
            '${muon.energy.toStringAsFixed(1)} GeV',
          ),
          _buildValue(colors, 'pₜ', '${muon.pt.toStringAsFixed(1)} GeV'),
          _buildValue(colors, 'η', formatSigned(muon.eta)),
          _buildValue(colors, 'φ', '${formatSigned(muon.phi)} rad'),
          const SizedBox(height: 2),
          Text(
            muon.charge > 0
                ? 'The positive muon curves one way in the magnetic field.'
                : 'The negative muon curves the other way.',
            style: AppText.tiny.copyWith(color: colors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildValue(AppColors colors, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label, style: AppText.caption.copyWith(color: colors.textMuted)),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppText.badge,
            ),
          ),
        ],
      ),
    );
  }

  // The text changes when the collision is already in the notebook.
  Widget _buildSaveButton() {
    return ListenableBuilder(
      listenable: notebookStore,
      builder: (context, _) {
        final entry = notebookStore.find(collision);
        return PrimaryButton(
          text: entry == null ? 'Save to Notebook' : 'Edit saved note',
          onPressed: () async {
            final saved = entry == null
                ? await showSaveDialog(context, collision)
                : await showEditDialog(context, entry);
            if (!saved || !context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Saved in your notebook.')),
            );
          },
        );
      },
    );
  }
}
