import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/session_controller.dart';
import '../services/guide_api.dart';
import 'explore_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _avatar = TextEditingController();
  bool _register = false;
  bool _busy = false;

  @override
  void dispose() {
    for (final controller in [_name, _email, _password, _avatar]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit({bool google = false}) async {
    if (_busy || (!google && !_form.currentState!.validate())) return;
    final session = context.read<SessionController>();
    setState(() => _busy = true);
    try {
      if (google) {
        await session.loginWithGoogle();
      } else {
        final email = _email.text.trim();
        final password = _password.text;
        if (_register) {
          await session.api.register(
            _name.text.trim(),
            email,
            password,
            _avatar.text.trim(),
          );
          if (!mounted) return;
          setState(() => _register = false);
          _message('Conta criada. Entre com seu e-mail e senha.');
        } else {
          await session.login(email, password);
        }
      }
    } on GuideException catch (error) {
      if (mounted) _message(error.message);
    } on Exception {
      if (mounted) {
        _message(
          google
              ? 'Falha no login Google. Confira a conexão e a configuração do Firebase.'
              : 'Falha ao acessar a conta. Tente novamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool obscure = false,
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      enabled: !_busy,
      obscureText: obscure,
      keyboardType: keyboard,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_register ? 'Criar conta' : 'Guia Turístico Itália'),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_register)
                  _field(
                    _name,
                    'Nome',
                    validator: (value) =>
                        value!.trim().isEmpty ? 'Informe o nome.' : null,
                  ),
                _field(
                  _email,
                  'E-mail',
                  keyboard: TextInputType.emailAddress,
                  validator: (value) => value!.trim().contains('@')
                      ? null
                      : 'Informe um e-mail válido.',
                ),
                _field(
                  _password,
                  'Senha',
                  obscure: true,
                  validator: (value) =>
                      value!.isEmpty ? 'Informe a senha.' : null,
                ),
                if (_register)
                  _field(
                    _avatar,
                    'URL da foto de perfil (opcional)',
                    keyboard: TextInputType.url,
                    validator: (value) {
                      if (value!.trim().isEmpty) return null;
                      final url = Uri.tryParse(value.trim());
                      return url != null &&
                              url.scheme == 'https' &&
                              url.host.isNotEmpty
                          ? null
                          : 'Informe um link HTTPS válido.';
                    },
                  ),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: Text(_register ? 'Cadastrar' : 'Entrar'),
                ),
                if (!_register)
                  OutlinedButton(
                    onPressed: _busy ? null : () => _submit(google: true),
                    child: const Text('Entrar com Google'),
                  ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() => _register = !_register),
                  child: Text(_register ? 'Voltar para entrar' : 'Criar conta'),
                ),
                if (!_register)
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => Navigator.push<void>(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ExploreScreen(),
                            ),
                          ),
                    child: const Text('Explorar como visitante'),
                  ),
                if (_busy) const LinearProgressIndicator(),
              ],
            ),
          ),
          Image.asset('bancoimagens/rodapeguiaitalia.png', fit: BoxFit.contain),
        ],
      ),
    ),
  );
}
