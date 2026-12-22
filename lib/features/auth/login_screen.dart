import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../registration/registration_screen.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../widgets/common.dart';
import '../../widgets/site_footer.dart';
import '../courses/free_lessons_screen.dart';
import '../profile/language_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _specialty = TextEditingController();
  bool _registerMode = false;
  bool _asTrainer = false;
  bool _busy = false;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    _specialty.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    final backend = ref.read(backendProvider);
    await runGuarded(context, () async {
      if (_registerMode) {
        await backend.register(
          name: _name.text.trim(),
          email: _email.text,
          password: _password.text,
          asTrainer: _asTrainer,
          specialty: _specialty.text.trim(),
        );
      } else {
        await backend.signIn(_email.text, _password.text);
      }
    });
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _google() async {
    setState(() => _busy = true);
    await runGuarded(
      context,
      () => ref.read(backendProvider).signInWithGoogle(),
    );
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _forgot() async {
    final l = context.l10n;
    if (!_email.text.contains('@')) {
      context.toast(l.errInvalidEmail);
      return;
    }
    final ok = await runGuarded(
      context,
      () => ref.read(backendProvider).resetPassword(_email.text),
    );
    if (ok && mounted) context.toast(l.resetSent);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final isDemo = ref.watch(backendProvider).isDemo;
    final t = Theme.of(context).textTheme;

    String? required(String? v) =>
        (v == null || v.trim().isEmpty) ? l.requiredField : null;

    return Scaffold(
      appBar: AppBar(actions: const [LanguageButton()]),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: MaxWidth(
            width: 440,
            child: Form(
              key: _form,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: BrandLogo(size: 170)),
                    const SizedBox(height: 16),
                    Text(
                      _registerMode ? l.register : l.login,
                      textAlign: TextAlign.center,
                      style: t.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const FreeLessonsScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.play_circle_outline_rounded),
                      label: Text(l.browseFreeLessons),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const RegistrationScreen(),
                        ),
                      ),
                      icon: const Icon(Icons.how_to_reg_outlined),
                      label: Text(l.regOpenForm),
                    ),
                    const SizedBox(height: 12),
                    if (isDemo) ...[
                      _DemoBanner(text: l.demoBanner),
                      const SizedBox(height: 16),
                    ],
                    if (_registerMode) ...[
                      TextFormField(
                        controller: _name,
                        decoration: InputDecoration(
                          labelText: l.fullName,
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        validator: required,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _email,
                      decoration: InputDecoration(
                        labelText: l.email,
                        prefixIcon: const Icon(Icons.alternate_email),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: (v) => (v == null || !v.contains('@'))
                          ? l.errInvalidEmail
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        labelText: l.password,
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      autofillHints: [
                        if (_registerMode)
                          AutofillHints.newPassword
                        else
                          AutofillHints.password,
                      ],
                      onFieldSubmitted: (_) => _submit(),
                      validator: (v) => (v == null || v.length < 6)
                          ? l.errWeakPassword
                          : null,
                    ),
                    if (_registerMode) ...[
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l.iAmTrainer),
                        subtitle: _asTrainer
                            ? Text(l.trainerPendingNote)
                            : null,
                        value: _asTrainer,
                        onChanged: (v) => setState(() => _asTrainer = v),
                      ),
                      if (_asTrainer)
                        TextFormField(
                          controller: _specialty,
                          decoration: InputDecoration(
                            labelText: l.specialty,
                            prefixIcon: const Icon(
                              Icons.workspace_premium_outlined,
                            ),
                          ),
                          validator: required,
                        ),
                    ] else
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: _busy ? null : _forgot,
                          child: Text(l.forgotPassword),
                        ),
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(_registerMode ? l.register : l.login),
                    ),
                    const SizedBox(height: 16),
                    _OrDivider(text: l.orDivider),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _google,
                      icon: const _GoogleMark(),
                      label: Text(l.continueWithGoogle),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () =>
                                setState(() => _registerMode = !_registerMode),
                      child: Text(_registerMode ? l.haveAccount : l.noAccount),
                    ),
                    const AchievementsSection(),
                    const SiteFooter(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoBanner extends StatelessWidget {
  const _DemoBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.science_outlined, color: scheme.onTertiaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: SelectableText(
              text,
              style: TextStyle(color: scheme.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

/// A simple "G" mark for the Google button (no image asset needed).
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w900,
        color: Color(0xFF4285F4),
      ),
    );
  }
}
