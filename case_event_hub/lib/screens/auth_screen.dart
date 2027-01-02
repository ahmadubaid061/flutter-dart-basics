import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _rollNo = TextEditingController();
  final _department = TextEditingController();
  final _phone = TextEditingController();
  bool _isSignUp = false;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [
      _name,
      _email,
      _password,
      _rollNo,
      _department,
      _phone
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      if (_isSignUp) {
        await AuthService().signUp(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          rollNo: _rollNo.text.trim(),
          department: _department.text.trim(),
          phone: _phone.text.trim(),
        );
      } else {
        await AuthService().login(_email.text.trim(), _password.text);
      }
      if (mounted) Navigator.pop(context);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      final message = e is FirebaseAuthException ? e.message : e.code;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message ?? 'Something went wrong')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _field(TextEditingController controller, String label,
      {bool hidden = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        obscureText: hidden,
        decoration: InputDecoration(
            labelText: label, border: const OutlineInputBorder()),
        validator: (v) =>
            v == null || v.trim().isEmpty ? '$label is required' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isSignUp ? 'Create account' : 'Login')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_isSignUp) _field(_name, 'Name'),
            _field(_email, 'Email'),
            _field(_password, 'Password', hidden: true),
            if (_isSignUp) _field(_rollNo, 'Roll No'),
            if (_isSignUp) _field(_department, 'Department'),
            if (_isSignUp) _field(_phone, 'Phone (WhatsApp)'),
            FilledButton(
              onPressed: _loading ? null : _submit,
              child: Text(_loading
                  ? 'Please wait...'
                  : _isSignUp
                      ? 'Sign Up'
                      : 'Login'),
            ),
            TextButton(
              onPressed: () => setState(() => _isSignUp = !_isSignUp),
              child: Text(_isSignUp
                  ? 'I already have an account'
                  : 'Create a new account'),
            ),
          ],
        ),
      ),
    );
  }
}
