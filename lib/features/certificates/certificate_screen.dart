import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/providers.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';

/// Completion certificate for one course, in the app's current language,
/// with a button that saves it as a PDF.
class CertificateScreen extends ConsumerStatefulWidget {
  const CertificateScreen({
    required this.course,
    required this.completedAt,
    super.key,
  });

  final Course course;
  final DateTime completedAt;

  @override
  ConsumerState<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends ConsumerState<CertificateScreen> {
  final _boundary = GlobalKey();
  bool _busy = false;
  bool _recordFailed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_record());
  }

  /// Saves the public record behind the QR code. A failure doesn't block the
  /// certificate; it shows a short note instead.
  Future<void> _record() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    final c = widget.course;
    try {
      await ref
          .read(backendProvider)
          .issueCertificate(
            CertificateRecord(
              number: certificateNumber(user.id, c.id),
              userId: user.id,
              traineeName: _nameOf(user),
              courseId: c.id,
              courseTitle: c.title,
              trainerName: c.trainerName,
              completedAt: widget.completedAt,
            ),
          );
    } on Object catch (e) {
      debugPrint('Certificate record failed: $e');
      if (mounted) setState(() => _recordFailed = true);
    }
  }

  Future<void> _download() async {
    setState(() => _busy = true);
    await runGuarded(context, () async {
      final render =
          _boundary.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final image = await render.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final doc = pw.Document()
        ..addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4.landscape,
            margin: pw.EdgeInsets.zero,
            build: (_) => pw.Center(
              child: pw.Image(
                pw.MemoryImage(bytes!.buffer.asUint8List()),
                fit: pw.BoxFit.contain,
              ),
            ),
          ),
        );
      await Printing.sharePdf(
        bytes: await doc.save(),
        filename: 'GeniusWay-certificate.pdf',
      );
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final user = ref.watch(currentUserProvider)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.certificate)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: MaxWidth(
          width: 960,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FittedBox(
                child: RepaintBoundary(
                  key: _boundary,
                  child: CertificateView(
                    traineeName: _nameOf(user),
                    course: widget.course,
                    date: widget.completedAt,
                    number: certificateNumber(user.id, widget.course.id),
                  ),
                ),
              ),
              if (_recordFailed) ...[
                const SizedBox(height: 12),
                Text(
                  l.certificateNotRecorded,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _busy ? null : _download,
                icon: const Icon(Icons.download_rounded),
                label: Text(l.downloadCertificate),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _nameOf(AppUser user) => user.name.isNotEmpty ? user.name : user.email;

/// Public address of the site, used for links printed on certificates.
const siteUrl = 'https://usamamtaleb-ops.github.io/GeniusWay/';

/// The page that the certificate's QR code opens.
String verifyUrl(String number) => '$siteUrl?verify=$number';

/// A short, stable reference printed on the certificate.
String certificateNumber(String userId, String courseId) {
  var h = 0x811C9DC5;
  for (final c in '$userId|$courseId'.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xFFFFFFFF;
  }
  return 'GW-${h.toRadixString(16).toUpperCase().padLeft(8, '0')}';
}

/// The certificate artwork: fixed 1123×794 (A4 landscape at 96 dpi).
class CertificateView extends StatelessWidget {
  const CertificateView({
    required this.traineeName,
    required this.course,
    required this.date,
    required this.number,
    super.key,
  });

  final String traineeName;
  final Course course;
  final DateTime date;
  final String number;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    const ink = Color(0xFF2B2B2B);
    TextStyle s(double size, {FontWeight w = FontWeight.w500, Color? c}) =>
        TextStyle(fontSize: size, fontWeight: w, color: c ?? ink, height: 1.3);

    return Container(
      width: 1123,
      height: 794,
      color: Colors.white,
      padding: const EdgeInsets.all(22),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Brand.purple, width: 6),
        ),
        padding: const EdgeInsets.all(8),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFC9A227), width: 2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 64, vertical: 36),
          child: Column(
            children: [
              const BrandLogo(size: 96),
              const SizedBox(height: 12),
              Text(
                l.certificateTitle,
                style: s(44, w: FontWeight.w800, c: Brand.purple),
              ),
              const SizedBox(height: 18),
              Text(l.certifyThat, style: s(22, c: Brand.gray)),
              const SizedBox(height: 10),
              Text(
                traineeName,
                textAlign: TextAlign.center,
                maxLines: 1,
                style: s(40, w: FontWeight.w800),
              ),
              Container(
                width: 460,
                height: 2,
                margin: const EdgeInsets.symmetric(vertical: 10),
                color: const Color(0xFFC9A227),
              ),
              Text(l.completedCourse, style: s(22, c: Brand.gray)),
              const SizedBox(height: 10),
              Text(
                course.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: s(30, w: FontWeight.w700, c: Brand.purple),
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _Field(label: l.trainerLabel, value: course.trainerName),
                  const Spacer(),
                  SoftwareBadge(
                    software: course.software,
                    category: course.category,
                    size: 72,
                  ),
                  const SizedBox(width: 24),
                  Column(
                    children: [
                      QrImageView(
                        data: verifyUrl(number),
                        size: 84,
                        padding: EdgeInsets.zero,
                        backgroundColor: Colors.white,
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: Brand.purple,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(l.scanToVerify, style: s(12, c: Brand.gray)),
                    ],
                  ),
                  const Spacer(),
                  _Field(
                    label: l.dateLabel,
                    value: DateFormat.yMMMMd(locale).format(date),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                '${l.certificateNo}: $number',
                textDirection: TextDirection.ltr,
                style: s(13, c: Brand.grayLight),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          Container(
            height: 1.5,
            margin: const EdgeInsets.symmetric(vertical: 6),
            color: Brand.grayLight,
          ),
          Text(label, style: const TextStyle(fontSize: 15, color: Brand.gray)),
        ],
      ),
    );
  }
}
