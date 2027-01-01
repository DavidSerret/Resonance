part of 'profile_page.dart';

class _ProfilePageState extends State<ProfilePage> {
  Future<void> _edit(AppUser user) async {
    await showDialog<void>(
      context: context,
      barrierColor: AppColors.scrim,
      builder: (_) => _EditProfileDialog(user: user),
    );
    if (mounted) setState(() {}); // shows the new name
  }

  void _logout() {
    // Removes every screen below, so nobody can go back into the account.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
      (route) => false,
    );
    userStore.logout();
    // The next user starts from the beginning.
    selectionStore.select(const EventSelection());
    selectionStore.selectDataset(Dataset.run2010);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final user = userStore.currentUser;
    if (user == null) return const Scaffold();

    return Scaffold(
      body: PageBody(
        children: [
          const BackHeader(title: 'Home'),
          const SizedBox(height: 18),
          const PageTitle(
            eyebrow: 'Your account',
            title: 'Profile',
            subtitle: 'Manage your student profile.',
          ),
          const SizedBox(height: 20),
          AppCard(
            radius: 17,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildUserRow(colors, user),
                _buildInfo(colors, 'Email', user.email),
                _buildInfo(colors, 'University', user.university),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildThemeCard(),
          const SizedBox(height: 20),
          PrimaryButton(text: 'Edit Profile', onPressed: () => _edit(user)),
          const SizedBox(height: 15),
          SecondaryButton(
            text: 'Logout',
            textColor: colors.positive,
            onPressed: _logout,
          ),
        ],
      ),
    );
  }

  Widget _buildThemeCard() {
    return AppCard(
      radius: 17,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Theme', style: AppText.cardTitle),
          const SizedBox(height: 12),
          // Listens to the store because going from System to Light may not
          // change any colour, and then the page is not built again.
          ListenableBuilder(
            listenable: themeStore,
            builder: (context, _) => SegmentedSelector<ThemeMode>(
              options: const {
                ThemeMode.system: 'System',
                ThemeMode.light: 'Light',
                ThemeMode.dark: 'Dark',
              },
              selected: themeStore.mode,
              onChanged: themeStore.setMode,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserRow(AppColors colors, AppUser user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: colors.accentSoft,
          child: Text(
            user.initials,
            style: AppText.brand.copyWith(color: colors.accent),
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.name, style: AppText.brand),
              const SizedBox(height: 3),
              Text(
                'Student',
                style: AppText.bodySmall.copyWith(color: colors.textMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Divider, small label and value.
  Widget _buildInfo(AppColors colors, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Divider(height: 1, color: colors.border),
        const SizedBox(height: 14),
        Text(label, style: AppText.small.copyWith(color: colors.textMuted)),
        const SizedBox(height: 3),
        Text(value, style: AppText.button),
      ],
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final AppUser user;

  const _EditProfileDialog({required this.user});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _busy = false; // ignores a second tap while saving
  late final _nameController = TextEditingController(text: widget.user.name);
  late final _universityController = TextEditingController(
    text: widget.user.university,
  );

  @override
  void dispose() {
    _nameController.dispose();
    _universityController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    _busy = true;
    await userStore
        .updateProfile(
          name: _nameController.text.trim(),
          university: _universityController.text.trim(),
        )
        .whenComplete(() => _busy = false);
    if (mounted) Navigator.pop(context);
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Required' : null;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AppDialog(
        title: 'Edit profile',
        children: [
          LabeledField(
            label: 'Name',
            controller: _nameController,
            validator: _required,
            tinted: true,
          ),
          const SizedBox(height: 14),
          LabeledField(
            label: 'University',
            controller: _universityController,
            validator: _required,
            tinted: true,
          ),
          const SizedBox(height: 14),
          PrimaryButton(text: 'Save changes', onPressed: _save),
          const SizedBox(height: 10),
          SecondaryButton(
            text: 'Cancel',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }
}
