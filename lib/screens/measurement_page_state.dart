part of 'measurement_page.dart';

class _MeasurementPageState extends State<MeasurementPage> {
  static const _jpsiText =
      'The tail at low masses appears because muons sometimes emit a photon '
      'and lose energy. With all the collisions, the J/ψ and the Υ come out '
      'low by about the same proportion, 0.1%, in both years. That points to '
      'the momentum scale of the muons, which is not calibrated.';

  // One text per peak, in the same order as the fits.
  static const _explanations2010 = [
    _jpsiText,
    'Three related particles overlap here, and we measured the mass of the '
        'first. In both years this one and the J/ψ are low by about the same '
        'proportion, which points to the momentum scale of the muons, without '
        'calibration.',
    'The Z lives for such a short time that its mass is naturally spread '
        'out, and the detector adds some more blur. There are few Z bosons '
        'here, so the error is larger.',
  ];
  static const _explanations2012 = [
    _jpsiText,
    'Now the three particles are clearly separated. In both years the first '
        'one and the J/ψ are low by about the same proportion, which points '
        'to the momentum scale of the muons, without calibration.',
    'The Z lives for such a short time that its mass is naturally spread '
        'out, and the detector adds some more blur. The model does not include '
        'the photons that the muons emit.',
  ];

  late Future<MeasurementResults> _results;
  int? _passed; // collisions that pass the cuts, null while loading
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _measure();
    selectionStore.addListener(_measureAgain);
  }

  @override
  void dispose() {
    selectionStore.removeListener(_measureAgain);
    super.dispose();
  }

  void _measureAgain() => setState(_measure);

  void _measure() {
    _results = selectionStore.dataset == Dataset.run2010
        ? _measure2010()
        : _measure2012();
  }

  Future<MeasurementResults> _measure2010() {
    final selection = selectionStore.selection;
    _passed = selection.apply(widget.collisions).length;
    _total = widget.collisions.length;
    // In another isolate, so the interface does not freeze.
    return compute(
      measureAll,
      MeasurementInput.from(widget.collisions, selection),
    );
  }

  Future<MeasurementResults> _measure2012() async {
    final region = selectionStore.selection.region;
    _passed = null;
    final histograms = await loadDimuonHistograms();
    // The user may have changed the dataset or the region while it loaded.
    if (mounted &&
        selectionStore.dataset == Dataset.run2012 &&
        selectionStore.selection.region == region) {
      setState(() {
        _passed = histograms.selected[region];
        _total = histograms.eventsRead;
      });
    }
    return compute(
      measureAll,
      MeasurementInput.fromHistograms(histograms, region),
    );
  }

  @override
  Widget build(BuildContext context) {
    final explanations = selectionStore.dataset == Dataset.run2010
        ? _explanations2010
        : _explanations2012;
    return Scaffold(
      body: FutureBuilder<MeasurementResults>(
        future: _results,
        builder: (context, snapshot) {
          final landscape = isPhoneLandscape(context);
          final results = snapshot.data;
          final children = [
            const DatasetSelector(),
            const SizedBox(height: 14),
            if (_passed != null) ...[
              SelectionCard(passed: _passed!, total: _total),
              const SizedBox(height: 14),
            ],
            // After a change of the cuts the old results are still there, so
            // it checks that the new ones are ready.
            if (snapshot.connectionState != ConnectionState.done)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (results == null)
              Text('Error: ${snapshot.error}')
            else ...[
              if (selectionStore.dataset == Dataset.run2012) ...[
                _buildExplanation(
                  'With millions of events, the details missing in the models '
                  '(muons that emit photons, a mix of resolutions, the '
                  'simulation of the detector) matter more than the '
                  'randomness of counting.',
                ),
                const SizedBox(height: 14),
              ],
              for (final (index, peak) in results.peaks.indexed) ...[
                _buildPeak(peak, explanations[index], landscape),
                const SizedBox(height: 14),
              ],
              _buildResolution(results.regions, landscape),
              const SizedBox(height: 14),
            ],
          ];
          return landscape
              ? _buildLandscape(children)
              : _buildPortrait(children);
        },
      ),
    );
  }

  Widget _buildPortrait(List<Widget> children) {
    return PageBody(
      children: [
        const BackHeader(title: 'Histogram'),
        const SizedBox(height: 8),
        _buildTitle(),
        const SizedBox(height: 14),
        ...children,
      ],
    );
  }

  Widget _buildLandscape(List<Widget> children) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: Column(
          children: [
            const Row(
              children: [
                Expanded(child: BackHeader(title: 'Histogram')),
                Eyebrow('Mass spectrum'),
              ],
            ),
            Expanded(
              child: ListView(
                children: [
                  _buildTitle(compact: true),
                  const SizedBox(height: 10),
                  ...children,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle({bool compact = false}) {
    return PageTitle(
      eyebrow: 'Peak fits',
      title: 'Measurement',
      subtitle: 'The mass of each particle, measured from its peak.',
      compact: compact,
    );
  }

  // Card with a chart and its results: one above the other, or side by side
  // in landscape.
  Widget _buildCard({
    required String title,
    required String badge,
    required Widget chart,
    required Widget results,
    required bool landscape,
  }) {
    return AppCard(
      radius: AppRadius.largeCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppText.itemTitle)),
              AppBadge(badge),
            ],
          ),
          const SizedBox(height: 12),
          if (landscape)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 52, child: chart),
                const SizedBox(width: 18),
                Expanded(flex: 48, child: results),
              ],
            )
          else ...[
            chart,
            const SizedBox(height: 12),
            results,
          ],
        ],
      ),
    );
  }

  Widget _buildChart(CustomPainter painter, String legend) {
    final colors = AppColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 210,
          child: CustomPaint(painter: painter, child: const SizedBox.expand()),
        ),
        const SizedBox(height: 6),
        Text(legend, style: AppText.caption.copyWith(color: colors.textMuted)),
      ],
    );
  }

  Widget _buildPeak(PeakMeasurement peak, String explanation, bool landscape) {
    final colors = AppColors.of(context);
    final model = peak.fit.model;
    final badge = '${formatNumber(model.low)}–${formatNumber(model.high)} GeV';

    final systematics = peak.systematics;
    final total = peak.massWithTotalError;
    if (systematics == null || total == null) {
      return _buildMessage(
        model.name,
        badge,
        'Not enough collisions for this peak',
      );
    }

    final fit = peak.fit;
    final alpha = fit.alpha;
    final percent = (fit.mass.value / model.pdgMass - 1) * 100;
    // With several signals, the mass is the one of the first.
    final several = model.signalNames.length > 1;
    return _buildCard(
      title: model.name,
      badge: badge,
      landscape: landscape,
      chart: _buildChart(
        PeakPainter(fit: fit, colors: colors),
        'Points: data · Line: fit · Dashed: background',
      ),
      results: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildValue(
            several ? '${model.signalNames.first} mass' : 'Mass',
            '${formatWithSystematic(fit.mass.value, fit.mass.error, systematics.total)} GeV',
            highlight: true,
          ),
          Text(
            '± statistical ± systematic',
            textAlign: TextAlign.right,
            style: AppText.tiny.copyWith(color: colors.textMuted),
          ),
          const SizedBox(height: 3),
          _buildValue('Accepted (PDG)', '${formatNumber(model.pdgMass)} GeV'),
          _buildValue(
            'Difference',
            // The uncertainties of a bad fit cannot be trusted.
            fit.isTooSimple
                ? '${formatSigned(percent)}%'
                : '${formatSigned(percent)}% · '
                      '${formatSigned(total.pull(model.pdgMass), decimals: 1)} σ',
          ),
          _buildValue(
            'Resolution',
            // The Z is much wider than the other two, so it stays in GeV.
            model.pdgMass > 50
                ? '${formatMeasured(fit.sigma.value, fit.sigma.error)} GeV'
                : '${formatMeasured(fit.sigma.value * 1000, fit.sigma.error * 1000, digits: 1)} MeV',
          ),
          if (alpha != null)
            _buildValue(
              'Tail (α)',
              // Without an error when the fit did not have to find it.
              alpha.error > 0
                  ? formatMeasured(alpha.value, alpha.error)
                  : '${alpha.value.toStringAsFixed(2)} (fixed)',
            ),
          for (final (index, count) in fit.yields.indexed)
            _buildValue(
              '${model.signalNames[index]} events',
              formatMeasuredCount(count.value, count.error),
            ),
          _buildValue(
            'Fit quality',
            '${formatCount(fit.deviance.round())} / ${fit.degreesOfFreedom} · '
                '${formatPValue(fit.pValue)}',
          ),
          if (fit.isTooSimple) ...[
            const SizedBox(height: 8),
            Text(
              'This model is too simple for this much data, so the '
              'uncertainties are underestimated.',
              style: AppText.smallBold.copyWith(color: colors.positive),
            ),
          ],
          const SizedBox(height: 8),
          _buildExplanation(explanation),
        ],
      ),
    );
  }

  // Card without numbers, when the cuts leave too few collisions.
  Widget _buildMessage(String title, String badge, String message) {
    return AppCard(
      radius: AppRadius.largeCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppText.itemTitle)),
              AppBadge(badge),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: AppText.body.copyWith(
              color: AppColors.of(context).textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResolution(List<RegionFit> regions, bool landscape) {
    if (!regions.any((r) => r.jpsi.isReliable || r.upsilon.isReliable)) {
      return _buildMessage(
        'Detector resolution',
        'BY REGION',
        'Not enough collisions to measure it',
      );
    }
    return _buildCard(
      title: 'Detector resolution',
      badge: 'BY REGION',
      landscape: landscape,
      chart: _buildChart(
        ResolutionPainter(regions: regions, colors: AppColors.of(context)),
        'Left bar: J/ψ · Right bar: Υ(1S)',
      ),
      results: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final region in regions)
            _buildSigma('J/ψ ${region.region.label}', region.jpsi),
          const SizedBox(height: 6),
          for (final region in regions)
            _buildSigma('Υ(1S) ${region.region.label}', region.upsilon),
          const SizedBox(height: 8),
          _buildExplanation(
            'The barrel measures best. There, muons cross the magnetic field '
            'more squarely and go through less material. The percentage is '
            'the resolution divided by the mass.',
          ),
        ],
      ),
    );
  }

  // Resolution in MeV and as a percentage of the mass.
  Widget _buildSigma(String label, PeakFit fit) {
    if (!fit.isReliable) return _buildValue(label, 'Not enough collisions');
    final sigma = fit.sigma;
    final percent = sigma.value / fit.mass.value * 100;
    return _buildValue(
      label,
      '${formatMeasured(sigma.value * 1000, sigma.error * 1000)} MeV · '
      '${percent.toStringAsFixed(2)}%',
    );
  }

  Widget _buildExplanation(String text) {
    return Text(
      text,
      style: AppText.small.copyWith(color: AppColors.of(context).textMuted),
    );
  }

  Widget _buildValue(String label, String value, {bool highlight = false}) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label, style: AppText.small.copyWith(color: colors.textMuted)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppText.smallBold.copyWith(
                color: highlight ? colors.accent : colors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
