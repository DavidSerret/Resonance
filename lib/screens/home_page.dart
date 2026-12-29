import 'package:flutter/material.dart';

import '../data/user_store.dart';
import '../models/resonance.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/app_buttons.dart';
import '../widgets/app_icons.dart';
import '../widgets/common.dart';

class HomePage extends StatelessWidget {
  final VoidCallback onProfile;
  final VoidCallback onExplore;
  final VoidCallback onHistogram;

  const HomePage({
    super.key,
    required this.onProfile,
    required this.onExplore,
    required this.onHistogram,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final name = userStore.currentUser?.firstName ?? '';

    return PageBody(
      children: [
        BrandHeader(onProfile: onProfile),
        const SizedBox(height: 18),
        PageTitle(
          eyebrow: 'CMS Open Data',
          title: 'Hi, $name',
          subtitle:
              'Explore collisions and see how particle signatures emerge.',
        ),
        const SizedBox(height: 17),
        _buildBanner(colors),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: Text('Particle guide', style: AppText.section)),
            Text(
              '${resonances.length} resonances',
              style: AppText.caption.copyWith(color: colors.textMuted),
            ),
          ],
        ),
        const SizedBox(height: 18),
        // Same height for the three cards.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < resonances.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _buildParticleCard(colors, i)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        PrimaryButton(text: 'Explore Collisions', onPressed: onExplore),
        const SizedBox(height: 8),
        SecondaryButton(text: 'Mass Histogram', onPressed: onHistogram),
        const SizedBox(height: 18),
        Text(
          'CMS Open Data (CC0)',
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }

  Widget _buildBanner(AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.largeCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(child: Eyebrow('Discover by mass')),
              AppIcon(AppIconType.histogram, size: 25),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Find a particle peak',
            style: AppText.heading.copyWith(fontSize: 23),
          ),
          const SizedBox(height: 8),
          Text(
            'Add collisions to the histogram and watch peaks emerge.',
            style: AppText.body.copyWith(color: colors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildParticleCard(AppColors colors, int index) {
    final particle = resonances[index];
    // Each particle has its own colour.
    final (color, background) = switch (index) {
      0 => (colors.positive, colors.positiveSoft),
      1 => (colors.negative, colors.negativeSoft),
      _ => (colors.accent, colors.accentSoft),
    };

    return AppCard(
      padding: const EdgeInsets.fromLTRB(11, 11, 8, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppBadge('0${index + 1}', color: color, background: background),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              particle.fullName ?? particle.name,
              style: AppText.itemTitle.copyWith(fontSize: 17),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formatMass(particle.mass),
            style: AppText.badge.copyWith(color: color),
          ),
          const SizedBox(height: 6),
          Text(
            particle.description,
            style: AppText.caption.copyWith(color: colors.textMuted),
          ),
        ],
      ),
    );
  }
}
