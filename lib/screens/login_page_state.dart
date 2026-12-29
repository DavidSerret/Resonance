part of 'login_page.dart';

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false; // ignores a second tap while the database works

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_busy || !_formKey.currentState!.validate()) return;

    _busy = true;
    final ok = await userStore
        .login(_emailController.text, _passwordController.text)
        .whenComplete(() => _busy = false);
    if (!mounted) return;

    if (ok) {
      // Replaces Login, so the back button does not return here.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainPage()),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Wrong email or password.')));
    }
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Required' : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: PageBody(
          children: [
            const SizedBox(height: 45),
            const LogoTile(),
            const SizedBox(height: 20),
            const PageTitle(
              eyebrow: 'Resonance',
              title: 'Welcome back',
              subtitle: 'Log in to continue exploring CMS collisions.',
            ),
            const SizedBox(height: 20),
            LabeledField(
              label: 'Email',
              controller: _emailController,
              hint: 'you@university.edu',
              keyboardType: TextInputType.emailAddress,
              validator: _required,
            ),
            const SizedBox(height: 12),
            PasswordField(
              controller: _passwordController,
              hint: 'Your password',
              validator: _required,
            ),
            const SizedBox(height: 20),
            PrimaryButton(text: 'Log in', onPressed: _login),
            const SizedBox(height: 6),
            LinkLine(
              question: 'New to Resonance?',
              link: 'Register',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegistrationPage()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
