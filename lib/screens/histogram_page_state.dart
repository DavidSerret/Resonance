part of 'histogram_page.dart';

class _HistogramPageState extends State<HistogramPage> {
  static const _firstCount = 500;

  int _count = 0; // collisions added so far
  late MassHistogram _histogram;

  @override
  void initState() {
    super.initState();
    _showCollisions(_firstCount);
  }

  // Each tap doubles the amount: 500, 1000, 2000... up to the total.
  void _addCollisions() => setState(() => _showCollisions(_count * 2));

  void _showCollisions(int count) {
    _count = min(count, widget.collisions.length);
    _histogram = MassHistogram.fromCollisions(widget.collisions.take(_count));
  }

  @override
  Widget build(BuildContext context) {
    return isPhoneLandscape(context) ? _buildLandscape() : _buildPortrait();
  }

  Widget _buildPortrait() {
    final colors = AppColors.of(context);
    return PageBody(
      children: [
        BrandHeader(onProfile: widget.onProfile),
        const SizedBox(height: 18),
        _buildTitle(),
        const SizedBox(height: 14),
        SizedBox(height: 385, child: _buildChartCard()),
        const SizedBox(height: 16),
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
          style: AppText.small.copyWith(color: colors.textMuted),
        ),
      ],
    );
  }

  Widget _buildLandscape() {
    final colors = AppColors.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
        child: Column(
          children: [
            const Row(
              children: [
                Expanded(child: BrandHeader()),
                Eyebrow('Mass spectrum'),
              ],
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 68, child: _buildChartCard()),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 32,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildTitle(compact: true),
                          const SizedBox(height: 10),
                          _buildCounterBox(colors),
                          const SizedBox(height: 10),
                          _buildAddButton(),
                          const SizedBox(height: 7),
                          Text(
                            'Each tap doubles the number of collisions. '
                            'CMS 2010, record 700.',
                            style: AppText.small.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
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
      subtitle: 'Watch peaks emerge as more collisions are added.',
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
    final colors = AppColors.of(context);
    return AppCard(
      radius: AppRadius.largeCard,
      padding: const EdgeInsets.all(13),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('Dimuon mass', style: AppText.cardTitle)),
              const AppBadge('LOG SCALE'),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: CustomPaint(
              painter: HistogramPainter(histogram: _histogram, colors: colors),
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
                  'Peak regions · Opposite charge · 0.5 GeV bins',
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
}
