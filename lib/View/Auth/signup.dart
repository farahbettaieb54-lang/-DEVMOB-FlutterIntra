import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../widgets/comment_box.dart';
import 'login.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _admin = false;
  bool _busy = false;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().signUp(
          name: _name.text, email: _email.text, password: _pass.text, requestAdmin: _admin);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) snack(context, AuthService.message(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6, top: 14),
        child: Text(t, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      );

  Widget _role(String label, IconData icon, bool value) {
    final selected = _admin == value;
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _admin = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? cs.primary.withAlpha(22) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? cs.primary : Theme.of(context).dividerColor, width: selected ? 1.5 : 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: selected ? cs.primary : null),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: selected ? cs.primary : null)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? req(String? v) => (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeader(),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const AuthTabs(signup: true),
                        _label('Nom et prénom'),
                        TextFormField(controller: _name, decoration: const InputDecoration(hintText: 'Alexandre Dubois'), validator: req),
                        _label('Email professionnel'),
                        TextFormField(
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(hintText: 'alexandre.dubois@entreprise.com'),
                          validator: (v) => (v == null || !v.contains('@')) ? 'Adresse e-mail invalide' : null,
                        ),
                        _label('Mot de passe'),
                        TextFormField(
                          controller: _pass,
                          obscureText: true,
                          decoration: const InputDecoration(hintText: '••••••••'),
                          validator: (v) => (v == null || v.length < 6) ? '6 caractères minimum' : null,
                        ),
                        _label('Confirmer le mot de passe'),
                        TextFormField(
                          controller: _confirm,
                          obscureText: true,
                          decoration: const InputDecoration(hintText: '••••••••'),
                          validator: (v) => v != _pass.text ? 'Les mots de passe ne correspondent pas' : null,
                        ),
                        _label('Je m\'inscris en tant que'),
                        Row(children: [
                          _role('Employé', Icons.person_outline, false),
                          const SizedBox(width: 10),
                          _role('Admin', Icons.shield_outlined, true),
                        ]),
                        AnimatedSize(
                          duration: const Duration(milliseconds: 200),
                          child: _admin
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    'Le rôle administrateur doit être validé par un administrateur existant. '
                                    'En attendant, votre compte est créé en tant qu\'employé.',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _busy ? null : _submit,
                          child: _busy
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [Text('Créer mon compte'), SizedBox(width: 8), Icon(Icons.arrow_forward, size: 18)],
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
