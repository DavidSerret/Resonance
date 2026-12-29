part of 'collisions_page.dart';

enum ChargeFilter { all, opposite, same }

class _CollisionsPageState extends State<CollisionsPage> {
  static const double _minMass = 2;
  static const double _maxMass = 110;

  RangeValues _range = const RangeValues(_minMass, _maxMass);
  ChargeFilter _charge = ChargeFilter.all;
  late List<Collision> _filtered = widget.collisions;

  void _applyFilters() {
    setState(() {
      _filtered = widget.collisions.where((c) {
        final massOk = c.mass >= _range.start && c.mass <= _range.end;
        final chargeOk = switch (_charge) {
          ChargeFilter.all => true,
          ChargeFilter.opposite => c.isOppositeCharge,
          ChargeFilter.same => !c.isOppositeCharge,
        };
        return massOk && chargeOk;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          // Slivers let the header and the long list scroll together, and
          // only the visible rows are built.
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 14),
                sliver: SliverToBoxAdapter(child: _buildTop()),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                sliver: SliverList.builder(
                  itemCount: _filtered.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _buildRow(_filtered[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTop() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BrandHeader(onProfile: widget.onProfile),
        const SizedBox(height: 18),
        const PageTitle(
          eyebrow: 'Event explorer',
          title: 'Collisions',
          subtitle: 'Filter events by mass or muon charge.',
        ),
        const SizedBox(height: 13),
        _buildFilters(),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(
              child: Text(
                'Showing ${formatCount(_filtered.length)} of '
                '${formatCount(widget.collisions.length)}',
                style: AppText.label,
              ),
            ),
            const Eyebrow('CMS Open Data'),
          ],
        ),
      ],
    );
  }

  Widget _buildFilters() {
    final colors = AppColors.of(context);
    return AppCard(
      radius: 17,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text('Mass range', style: AppText.cardTitle)),
              Text(
                '${_range.start.round()}–${_range.end.round()} GeV',
                style: AppText.smallBold.copyWith(color: colors.accent),
              ),
            ],
          ),
          SizedBox(
            height: 46,
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 4,
                activeTrackColor: colors.accent,
                inactiveTrackColor: colors.accentSoft,
                activeTickMarkColor: Colors.transparent,
                inactiveTickMarkColor: Colors.transparent,
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 10),
                rangeThumbShape: _RingThumbShape(
                  color: colors.accent,
                  fill: colors.surface,
                ),
              ),
              child: RangeSlider(
                values: _range,
                min: _minMass,
                max: _maxMass,
                divisions: (_maxMass - _minMass).round(), // steps of 1 GeV
                semanticFormatterCallback: (value) => '${value.round()} GeV',
                onChanged: (values) {
                  _range = values;
                  _applyFilters();
                },
              ),
            ),
          ),
          _buildChargeSelector(colors),
        ],
      ),
    );
  }

  Widget _buildChargeSelector(AppColors colors) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.accentSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildChargeOption(colors, ChargeFilter.all, 'All'),
          _buildChargeOption(colors, ChargeFilter.opposite, 'Opposite'),
          _buildChargeOption(colors, ChargeFilter.same, 'Same'),
        ],
      ),
    );
  }

  Widget _buildChargeOption(AppColors colors, ChargeFilter value, String text) {
    final selected = value == _charge;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.badge),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.badge),
            onTap: () {
              _charge = value;
              _applyFilters();
            },
            child: SizedBox(
              height: 36,
              child: Center(
                child: Text(
                  text,
                  style: selected
                      ? AppText.smallBold
                      : AppText.small.copyWith(
                          color: colors.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRow(Collision collision) {
    final colors = AppColors.of(context);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => CollisionDetailPage(collision: collision),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Event #${collision.event}', style: AppText.label),
                const SizedBox(height: 2),
                Text(
                  formatMass(collision.mass),
                  style: AppText.small.copyWith(color: colors.textMuted),
                ),
              ],
            ),
          ),
          ChargeBadge(collision.muon1.charge),
          ChargeBadge(collision.muon2.charge),
          Icon(CupertinoIcons.chevron_right, size: 15, color: colors.textMuted),
        ],
      ),
    );
  }
}

/// White circle with a coloured border for the two ends of the slider.
class _RingThumbShape extends RangeSliderThumbShape {
  final Color color;
  final Color fill;

  const _RingThumbShape({required this.color, required this.fill});

  static const double _radius = 10;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size.fromRadius(_radius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    required SliderThemeData sliderTheme,
    TextDirection? textDirection,
    Thumb? thumb,
    bool? isPressed,
  }) {
    context.canvas.drawCircle(center, _radius, Paint()..color = color);
    context.canvas.drawCircle(center, _radius - 2, Paint()..color = fill);
  }
}
