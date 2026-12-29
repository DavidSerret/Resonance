part of 'registration_page.dart';

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _universityController = TextEditingController();
  bool _busy = false; // ignores a second tap while the database works

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _universityController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_busy || !_formKey.currentState!.validate()) return;

    final user = AppUser(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      university: _universityController.text.trim(),
    );
    _busy = true;
    final ok = await userStore
        .register(user, _passwordController.text)
        .whenComplete(() => _busy = false);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Account created. You can log in now.'
              : 'This email is already registered.',
        ),
      ),
    );
    if (ok) Navigator.pop(context);
  }

  void _clear() {
    _formKey.currentState!.reset(); // also removes the error messages
    _nameController.clear();
    _emailController.clear();
    _passwordController.clear();
    _universityController.clear();
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Required' : null;
  }

  // something@something.something, without spaces.
  String? _validateEmail(String? value) {
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return valid.hasMatch((value ?? '').trim()) ? null : 'Enter a valid email';
  }

  String? _validatePassword(String? value) {
    return (value ?? '').length < 8 ? 'Use at least 8 characters' : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: PageBody(
          children: [
            const BackHeader(title: 'Log in'),
            const SizedBox(height: 24),
            const LogoTile(),
            const SizedBox(height: 14),
            const PageTitle(
              eyebrow: 'Resonance',
              title: 'Create an account',
              subtitle: 'Start collecting clues from particle collisions.',
            ),
            const SizedBox(height: 14),
            LabeledField(
              label: 'Name',
              controller: _nameController,
              hint: 'Your name',
              validator: _required,
            ),
            const SizedBox(height: 12),
            LabeledField(
              label: 'Email',
              controller: _emailController,
              hint: 'you@university.edu',
              keyboardType: TextInputType.emailAddress,
              validator: _validateEmail,
            ),
            const SizedBox(height: 12),
            PasswordField(
              controller: _passwordController,
              hint: 'At least 8 characters',
              validator: _validatePassword,
            ),
            const SizedBox(height: 12),
            LabeledField(
              label: 'University',
              controller: _universityController,
              hint: 'Your university',
              validator: _required,
            ),
            const SizedBox(height: 14),
            PrimaryButton(text: 'Register', onPressed: _register),
            const SizedBox(height: 8),
            SecondaryButton(text: 'Clear', onPressed: _clear),
            LinkLine(
              question: 'Already have an account?',
              link: 'Log in',
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
