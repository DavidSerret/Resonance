part of 'main_page.dart';

class _MainPageState extends State<MainPage> {
  static const _collisionsTab = 1;
  static const _histogramTab = 2;

  late final Future<List<Collision>> _collisions;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _collisions = _loadData();
  }

  // Notes of the user that has just logged in, and then the collisions.
  Future<List<Collision>> _loadData() async {
    await notebookStore.load();
    return loadCollisions();
  }

  void _openTab(int tab) => setState(() => _tab = tab);

  Future<void> _openProfile() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
    );
    // The name may have changed, so Home has to be built again.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // The landscape histogram uses the whole screen.
    final fullScreen = _tab == _histogramTab && isPhoneLandscape(context);

    return Scaffold(
      body: FutureBuilder<List<Collision>>(
        future: _collisions,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final collisions = snapshot.data!;
          // IndexedStack keeps the state of the tabs that are not visible.
          return IndexedStack(
            index: _tab,
            children: [
              HomePage(
                onProfile: _openProfile,
                onExplore: () => _openTab(_collisionsTab),
                onHistogram: () => _openTab(_histogramTab),
              ),
              CollisionsPage(collisions: collisions, onProfile: _openProfile),
              HistogramPage(collisions: collisions, onProfile: _openProfile),
              NotebookPage(
                onProfile: _openProfile,
                onExplore: () => _openTab(_collisionsTab),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: fullScreen ? null : _buildBottomBar(),
    );
  }

  Widget _buildBottomBar() {
    final colors = AppColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              _buildTab(0, 'Home', (color) {
                return Icon(CupertinoIcons.house, size: 19, color: color);
              }),
              _buildTab(1, 'Collisions', (color) {
                return AppIcon(AppIconType.collision, size: 19, color: color);
              }),
              _buildTab(2, 'Histogram', (color) {
                return AppIcon(AppIconType.histogram, size: 17, color: color);
              }),
              _buildTab(3, 'Notebook', (color) {
                return Icon(CupertinoIcons.bookmark, size: 19, color: color);
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(int tab, String label, Widget Function(Color) icon) {
    final colors = AppColors.of(context);
    final selected = tab == _tab;
    final color = selected ? colors.accent : colors.textMuted;

    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkResponse(
          onTap: () => _openTab(tab),
          child: Padding(
            padding: const EdgeInsets.only(top: 9),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 27,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? colors.accentSoft : null,
                    borderRadius: BorderRadius.circular(AppRadius.badge),
                  ),
                  child: icon(color),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: AppText.tiny.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
