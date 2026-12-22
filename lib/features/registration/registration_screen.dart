import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/form_mailer.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../profile/language_button.dart';

/// Public registration page opened by a shared `?register=<id>` link, or
/// from the sign-in screen. Works without an account, like a Google Form.
///
/// [formId] names a [RegistrationForm] or a course; null or `all` lets the
/// visitor choose among open forms and published courses.
class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({this.formId, this.onOpenApp, super.key});

  final String? formId;

  /// Shown as "Open GeniusWay" when the page was opened from a link.
  final VoidCallback? onOpenApp;

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _city = TextEditingController();
  final _specialty = TextEditingController();
  final _notes = TextEditingController();

  /// Chosen form id in choice mode.
  String? _choice;
  bool _sending = false;
  CourseRegistration? _done;

  bool get _chooser => widget.formId == null || widget.formId == 'all';

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _city, _specialty, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Every form a visitor can pick: open admin forms, then courses.
  List<RegistrationForm> _options(SiteContent site, List<Course> courses) {
    final l = context.l10n;
    return [
      ...site.forms.where((f) => f.open),
      for (final c in courses)
        RegistrationForm.forCourse(
          c,
          price: c.isPaid ? l.priceLyd(c.price) : l.free,
        ),
      RegistrationForm(id: 'other', title: l.regOtherCourse),
    ];
  }

  RegistrationForm? _resolve(SiteContent site, List<Course> courses) {
    final options = _options(site, courses);
    if (_chooser) {
      return options.where((f) => f.id == _choice).firstOrNull;
    }
    final id = widget.formId!;
    final own = site.form(id);
    if (own != null) return own;
    return options.where((f) => f.id == id).firstOrNull;
  }

  Map<String, String> _labels() {
    final l = context.l10n;
    return {
      'form': l.regLabelForm,
      'name': l.regFullName,
      'phone': l.regPhone,
      'email': l.email,
      'city': l.regCity,
      'specialty': l.regSpecialty,
      'notes': l.regNotes,
    };
  }

  Future<void> _submit(RegistrationForm form, SiteContent site) async {
    if (!(_key.currentState?.validate() ?? false)) return;
    final l = context.l10n;
    final labels = _labels();
    final reg = CourseRegistration(
      id: '',
      formId: form.id,
      formTitle: form.title,
      courseId: form.courseId,
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      city: _city.text.trim(),
      specialty: _specialty.text.trim(),
      notes: _notes.text.trim(),
      createdAt: DateTime.now(),
    );
    setState(() => _sending = true);
    final saved = await runGuarded(
      context,
      () => ref.read(backendProvider).submitRegistration(reg),
    );
    if (saved && site.notifyEmail.isNotEmpty) {
      await emailRegistration(
        to: site.notifyEmail,
        subject: '${l.regMessageHeader}: ${reg.name}',
        fields: {
          for (final line in reg.summary(labels).split('\n'))
            line.split(': ').first: line.split(': ').skip(1).join(': '),
        },
      );
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (saved) _done = reg;
    });
  }

  void _reset() {
    for (final c in [_name, _phone, _email, _city, _specialty, _notes]) {
      c.clear();
    }
    setState(() => _done = null);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final site = ref.watch(siteContentProvider);
    final courses = ref.watch(publishedCoursesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.regFormTitle),
        actions: const [LanguageButton()],
      ),
      body: switch ((site, courses)) {
        (AsyncData(value: final s), AsyncData(value: final cs)) => _body(s, cs),
        (AsyncError(:final error), _) ||
        (_, AsyncError(:final error)) => ErrorView(
          error: error,
          onRetry: () => ref
            ..invalidate(siteContentProvider)
            ..invalidate(publishedCoursesProvider),
        ),
        _ => const LoadingView(),
      },
    );
  }

  Widget _body(SiteContent site, List<Course> courses) {
    final l = context.l10n;
    final form = _resolve(site, courses);
    final done = _done;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: MaxWidth(
        width: 620,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (done != null)
              _Done(
                registration: done,
                whatsapp: site.notifyWhatsapp,
                labels: _labels(),
                onAnother: _reset,
              )
            else if (!_chooser && form == null)
              EmptyView(icon: Icons.link_off_rounded, message: l.regNotFound)
            else ...[
              if (_chooser) ...[
                DropdownButtonFormField<String>(
                  initialValue: _choice,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l.regChoose,
                    prefixIcon: const Icon(Icons.event_note_outlined),
                  ),
                  items: [
                    for (final f in _options(site, courses))
                      DropdownMenuItem(
                        value: f.id,
                        child: Text(f.title, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => setState(() => _choice = v),
                ),
                const SizedBox(height: 16),
              ],
              if (form != null) ...[
                FormHeader(form: form),
                const SizedBox(height: 16),
                if (!form.open)
                  EmptyView(
                    icon: Icons.lock_clock_outlined,
                    message: l.regClosed,
                  )
                else
                  _fields(form, site),
              ],
            ],
            if (widget.onOpenApp != null) ...[
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: widget.onOpenApp,
                child: Text(l.openGeniusWay),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _fields(RegistrationForm form, SiteContent site) {
    final l = context.l10n;
    String? required(String? v) =>
        (v ?? '').trim().length < 2 ? l.regRequired : null;
    InputDecoration deco(String label, IconData icon, {String? hint}) =>
        InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
        );
    const gap = SizedBox(height: 12);
    return Form(
      key: _key,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              decoration: deco(l.regFullName, Icons.person_outline),
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: required,
            ),
            gap,
            TextFormField(
              controller: _phone,
              decoration: deco(
                l.regPhone,
                Icons.phone_outlined,
                hint: l.regPhoneHint,
              ),
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              validator: (v) =>
                  (v ?? '').replaceAll(RegExp(r'[^0-9]'), '').length < 9
                  ? l.regInvalidPhone
                  : null,
            ),
            gap,
            TextFormField(
              controller: _email,
              decoration: deco(l.regEmail, Icons.alternate_email),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: (v) {
                final t = (v ?? '').trim();
                return t.isEmpty || RegExp(r'^\S+@\S+\.\S+$').hasMatch(t)
                    ? null
                    : l.regInvalidEmail;
              },
            ),
            gap,
            TextFormField(
              controller: _city,
              decoration: deco(l.regCity, Icons.location_city_outlined),
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.addressCity],
              validator: required,
            ),
            gap,
            TextFormField(
              controller: _specialty,
              decoration: deco(
                l.regSpecialty,
                Icons.work_outline,
                hint: l.regSpecialtyHint,
              ),
              textInputAction: TextInputAction.next,
            ),
            gap,
            TextFormField(
              controller: _notes,
              decoration: deco(l.regNotes, Icons.notes_outlined),
              minLines: 2,
              maxLines: 5,
              maxLength: 1000,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _sending ? null : () => _submit(form, site),
              icon: _sending
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.how_to_reg_rounded),
              label: Text(l.regSubmit),
            ),
          ],
        ),
      ),
    );
  }
}

/// Poster and details of a form: what, who, when, where, price.
class FormHeader extends StatelessWidget {
  const FormHeader({required this.form, super.key});

  final RegistrationForm form;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final image = form.image.trim();
    Widget row(IconData icon, String label, String value) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Brand.purple),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (image.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 520),
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: image.startsWith('assets/')
                    ? Image.asset(image, fit: BoxFit.contain)
                    : Image.network(
                        image,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (form.price.isNotEmpty) ...[
                  Pill(
                    form.price,
                    color: const Color(0xFF2E7D32),
                    icon: Icons.sell_outlined,
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  form.title,
                  style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (form.trainer.isNotEmpty)
                  row(Icons.person_outline, l.regTrainer, form.trainer),
                if (form.when.isNotEmpty)
                  row(Icons.event_outlined, l.regWhen, form.when),
                if (form.place.isNotEmpty)
                  row(Icons.place_outlined, l.regPlace, form.place),
                if (form.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(form.description, style: t.bodyMedium),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({
    required this.registration,
    required this.whatsapp,
    required this.labels,
    required this.onAnother,
  });

  final CourseRegistration registration;
  final String whatsapp;
  final Map<String, String> labels;
  final VoidCallback onAnother;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context).textTheme;
    final text = '${l.regMessageHeader}\n${registration.summary(labels)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        const Icon(
          Icons.check_circle_rounded,
          size: 72,
          color: Color(0xFF2E7D32),
        ),
        const SizedBox(height: 12),
        Text(
          l.regDoneTitle,
          textAlign: TextAlign.center,
          style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          l.regDoneBody(registration.name),
          textAlign: TextAlign.center,
          style: t.bodyLarge,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF25D366),
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
          ),
          onPressed: () => openLink(
            context,
            'https://wa.me/$whatsapp?text=${Uri.encodeComponent(text)}',
          ),
          icon: const Icon(Icons.chat_rounded),
          label: Text(l.regConfirmWhatsapp),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: onAnother,
          icon: const Icon(Icons.person_add_alt_1_outlined),
          label: Text(l.regAnother),
        ),
      ],
    );
  }
}
