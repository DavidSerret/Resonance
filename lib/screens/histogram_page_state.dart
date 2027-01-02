part of 'histogram_page.dart';

class _HistogramPageState extends State<HistogramPage> {
  static const _firstCount = 500;

  late int _count = min(_firstCount, widget.collisions.length); // added so far
  List<Collision> _selected = []; // the ones added that pass the cuts
  late MassHistogram _histogram;
  // Histograms of 2012, loaded the first time that they are chosen.
  late final Future<DimuonHistograms> _dimuon = loadDimuonHistograms();

  // Each tap doubles the amount: 500, 1000, 2000... up to the total.
  void _addCollisions() {
    setState(() => _count = min(_count * 2, widget.collisions.length));
  }

  @override
  Widget build(BuildContext context) {
    // Builds again every time the dataset or the selection changes.
    return ListenableBuilder(
      listenable: selectionStore,
      builder: (context, _) {
        if (selectionStore.dataset == Dataset.run2012) return _build2012();
        _selected = selectionStore.selection.apply(
          widget.collisions.take(_count),
        );
        _histogram = MassHistogram.fromCollisions(_selected);
        return isPhoneLandscape(context)
            ? _buildLandscape(_buildChartCard(), _build2010Side())
            : _buildPortrait(_buildChartCard(), _build2010Controls());
      },
    );
  }

  Widget _build2012() {
    return FutureBuilder<DimuonHistograms>(
      future: _dimuon,
      builder: (context, snapshot) {
        final histograms = snapshot.data;
        final landscape = isPhoneLandscape(context);
        final chart = histograms == null
            ? Center(
                child: snapshot.hasError
                    ? Text('Error: ${snapshot.error}')
                    : const CircularProgressIndicator(),
              )
            : _buildSpectrumCard(histograms);
        final controls = [
          if (histograms != null) ..._build2012Controls(histograms),
        ];
        return landscape
            ? _buildLandscape(chart, controls)
            : _buildPortrait(chart, controls);
      },
    );
  }

  Widget _buildPortrait(Widget chart, List<Widget> controls) {
    return PageBody(
      children: [
        BrandHeader(onProfile: widget.onProfile),
        const SizedBox(height: 14),
        _buildTitle(),
        const SizedBox(height: 12),
        const DatasetSelector(),
        const SizedBox(height: 12),
        SizedBox(height: 370, child: chart),
        const SizedBox(height: 16),
        ...controls,
      ],
    );
  }

  List<Widget> _build2010Controls() {
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              '${formatCount(_count)} / ${formatCount(widget.collisions.length)}',
              style: AppText.itemTitle,
            ),
          ),
          const Eyebrow('CMS 2010 · Record 700'),
        ],
      ),
      const SizedBox(height: 12),
      _buildAddButton(),
      const SizedBox(height: 7),
      Text(
        'Each tap doubles the number of collisions.',
        style: AppText.small.copyWith(color: AppColors.of(context).textMuted),
      ),
      const SizedBox(height: 12),
      _buildMeasureButton(),
      const SizedBox(height: 12),
      _buildSelectionCard(),
    ];
  }

  List<Widget> _build2012Controls(DimuonHistograms histograms) {
    final region = selectionStore.selection.region;
    final selected = histograms.selected[region]!;
    return [
      const Eyebrow('CMS 2012 · Record 12341'),
      const SizedBox(height: 7),
      Text(
        '${formatCount(selected)} pairs of muons with opposite charge. The '
        'bump near 30 GeV is not a particle: it comes from the trigger, which '
        'chose the collisions to save.',
        style: AppText.small.copyWith(color: AppColors.of(context).textMuted),
      ),
      const SizedBox(height: 12),
      _buildMeasureButton(),
      const SizedBox(height: 12),
      SelectionCard(passed: selected, total: histograms.eventsRead),
    ];
  }

  // The same as in portrait, with the number of collisions in a box.
  List<Widget> _build2010Side() {
    final colors = AppColors.of(context);
    return [
      _buildCounterBox(colors),
      const SizedBox(height: 10),
      _buildAddButton(),
      const SizedBox(height: 7),
      Text(
        'Each tap doubles the number of collisions. CMS 2010, record 700.',
        style: AppText.small.copyWith(color: colors.textMuted),
      ),
      const SizedBox(height: 10),
      _buildMeasureButton(),
      const SizedBox(height: 10),
      _buildSelectionCard(),
    ];
  }

  Widget _buildLandscape(Widget chart, List<Widget> controls) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
        child: Column(
          children: [
            const Row(
              children: [
                Expanded(child: BrandHeader()),
                SizedBox(width: 380, child: DatasetSelector()),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 68, child: chart),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 32,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildTitle(compact: true),
                          const SizedBox(height: 10),
                          ...controls,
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
    return PageTitle(
      eyebrow: 'Particle discovery',
      title: 'Mass histogram',
      subtitle: selectionStore.dataset == Dataset.run2010
          ? 'Watch peaks emerge as more collisions are added.'
          : 'Every peak is a particle that decays into two muons.',
      compact: compact,
    );
  }

  Widget _buildCounterBox(AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.accentSoft,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(formatCount(_count), style: AppText.displaySmall),
          Eyebrow('of ${formatCount(widget.collisions.length)} collisions'),
        ],
      ),
    );
  }

  Widget _buildChartCard() {
    return _buildCard(
      badge: 'LOG SCALE',
      painter: HistogramPainter(
        histogram: _histogram,
        colors: AppColors.of(context),
      ),
      legend: 'Peak regions · Opposite charge · 0.5 GeV bins',
    );
  }

  Widget _buildSpectrumCard(DimuonHistograms histograms) {
    return _buildCard(
      badge: 'LOG-LOG SCALE',
      painter: SpectrumPainter(
        spectrum: histograms.spectrum[selectionStore.selection.region]!,
        colors: AppColors.of(context),
      ),
      legend: 'Opposite charge · 1,000 bins, wider at high mass',
    );
  }

  Widget _buildCard({
    required String badge,
    required CustomPainter painter,
    required String legend,
  }) {
    final colors = AppColors.of(context);
    return AppCard(
      radius: AppRadius.largeCard,
      padding: const EdgeInsets.all(13),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('Dimuon mass', style: AppText.cardTitle)),
              AppBadge(badge),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: CustomPaint(
              painter: painter,
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors.barPeak,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  legend,
                  style: AppText.caption.copyWith(color: colors.textMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton() {
    final allAdded = _count == widget.collisions.length;
    return PrimaryButton(
      text: allAdded ? 'All collisions added' : '+  Add collisions',
      onPressed: allAdded ? null : _addCollisions,
    );
  }

  Widget _buildSelectionCard() {
    return SelectionCard(passed: _selected.length, total: _count);
  }

  // It uses every collision that passes the cuts, not only the ones added.
  Widget _buildMeasureButton() {
    return SecondaryButton(
      text: 'Measure the peaks',
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => MeasurementPage(collisions: widget.collisions),
        ),
      ),
    );
  }
}
