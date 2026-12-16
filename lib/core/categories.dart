import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// A program's mark on course cards: a short code on a colored tile.
///
/// These are GeniusWay's own neutral marks, not the vendors' logos, so no
/// trademark artwork is shipped with the app.
class SoftwareMark {
  const SoftwareMark(this.code, this.color);

  final String code;
  final Color color;

  static const _marks = <String, SoftwareMark>{
    'AutoCAD': SoftwareMark('Ac', Color(0xFFC62828)),
    'SketchUp': SoftwareMark('Su', Color(0xFFD84315)),
    '3ds Max': SoftwareMark('3ds', Color(0xFF00838F)),
    'Rhino': SoftwareMark('Rh', Color(0xFF424242)),
    'Revit': SoftwareMark('Rv', Color(0xFF1565C0)),
    'ArchiCAD': SoftwareMark('Ar', Color(0xFF0277BD)),
    'Navisworks': SoftwareMark('Nw', Color(0xFF2E7D32)),
    'Tekla Structures': SoftwareMark('Tk', Color(0xFF283593)),
    'Civil 3D': SoftwareMark('C3D', Color(0xFF00695C)),
    'ReCap': SoftwareMark('Rc', Color(0xFF6A1B9A)),
    'InfraWorks': SoftwareMark('Iw', Color(0xFF558B2F)),
    'Primavera P6': SoftwareMark('P6', Color(0xFFB71C1C)),
    'Lumion': SoftwareMark('Lu', Color(0xFF0D47A1)),
    'Enscape': SoftwareMark('En', Color(0xFF37474F)),
    'Corona': SoftwareMark('Co', Color(0xFFEF6C00)),
    'V-Ray': SoftwareMark('V', Color(0xFF1B5E20)),
    'Twinmotion': SoftwareMark('Tm', Color(0xFF4527A0)),
    'D5 Render': SoftwareMark('D5', Color(0xFF212121)),
    'AI Rendering': SoftwareMark('AI', Color(0xFF00897B)),
    'Midjourney': SoftwareMark('Mj', Color(0xFF263238)),
    'Stable Diffusion': SoftwareMark('SD', Color(0xFF5E35B1)),
    'Veras': SoftwareMark('Ve', Color(0xFF00796B)),
    'ChatGPT': SoftwareMark('GPT', Color(0xFF10A37F)),
    'Robot Structural Analysis': SoftwareMark('Rb', Color(0xFF455A64)),
    'ETABS': SoftwareMark('ET', Color(0xFF1A237E)),
    'SAP2000': SoftwareMark('SAP', Color(0xFF0D47A1)),
    'SAFE': SoftwareMark('SF', Color(0xFF33691E)),
    'STAAD.Pro': SoftwareMark('ST', Color(0xFF4E342E)),
  };

  /// The mark for [software]; any other program gets its first letters on
  /// its field's color.
  static SoftwareMark of(String software) {
    final known = _marks[software];
    if (known != null) return known;
    final letters = software.replaceAll(RegExp('[^A-Za-z0-9]'), '');
    final code = letters.length <= 2 ? letters : letters.substring(0, 2);
    return SoftwareMark(
      code.isEmpty ? '?' : code,
      TrainingCategory.ofSoftware(software)?.color ?? const Color(0xFF5B2382),
    );
  }
}

/// Training fields offered on GeniusWay. Engineering software comes first:
/// it is the platform's main focus.
///
/// [key] is stored in Firestore (`courses.category`); names are localized.
class TrainingCategory {
  const TrainingCategory(
    this.key,
    this.icon,
    this.color, [
    this.software = const [],
  ]);

  final String key;
  final IconData icon;
  final Color color;

  /// Programs a course in this field can be about (stored in `courses.software`).
  final List<String> software;

  bool get isEngineering => key.startsWith('eng_');

  String label(AppLocalizations l) => switch (key) {
    'eng_cad' => l.catEngCad,
    'eng_bim' => l.catEngBim,
    'eng_civil' => l.catEngCivil,
    'eng_render' => l.catEngRender,
    'eng_ai' => l.catEngAi,
    'eng_structural' => l.catEngStructural,
    'management' => l.catManagement,
    'human_dev' => l.catHumanDev,
    'languages' => l.catLanguages,
    'medical' => l.catMedical,
    'methodologies' => l.catMethodologies,
    _ => l.catOther,
  };

  static const all = <TrainingCategory>[
    TrainingCategory('eng_cad', Icons.architecture_rounded, Color(0xFF5B2382), [
      'AutoCAD',
      'SketchUp',
      '3ds Max',
      'Rhino',
    ]),
    TrainingCategory('eng_bim', Icons.domain_rounded, Color(0xFF1565C0), [
      'Revit',
      'ArchiCAD',
      'Navisworks',
      'Tekla Structures',
    ]),
    TrainingCategory('eng_civil', Icons.add_road_rounded, Color(0xFF2E7D32), [
      'Civil 3D',
      'ReCap',
      'InfraWorks',
      'Primavera P6',
    ]),
    TrainingCategory(
      'eng_render',
      Icons.auto_awesome_rounded,
      Color(0xFFE65100),
      ['Lumion', 'Enscape', 'Corona', 'V-Ray', 'Twinmotion', 'D5 Render'],
    ),
    TrainingCategory(
      'eng_ai',
      Icons.psychology_alt_rounded,
      Color(0xFF00897B),
      ['AI Rendering', 'Midjourney', 'Stable Diffusion', 'Veras', 'ChatGPT'],
    ),
    TrainingCategory(
      'eng_structural',
      Icons.foundation_rounded,
      Color(0xFF455A64),
      ['Robot Structural Analysis', 'ETABS', 'SAP2000', 'SAFE', 'STAAD.Pro'],
    ),
    TrainingCategory(
      'management',
      Icons.business_center_rounded,
      Color(0xFF6A1B9A),
    ),
    TrainingCategory('human_dev', Icons.psychology_rounded, Color(0xFFAD1457)),
    TrainingCategory('languages', Icons.translate_rounded, Color(0xFF00838F)),
    TrainingCategory(
      'medical',
      Icons.medical_services_rounded,
      Color(0xFFC62828),
    ),
    TrainingCategory('methodologies', Icons.school_rounded, Color(0xFF4E342E)),
    TrainingCategory(
      'other',
      Icons.lightbulb_outline_rounded,
      Color(0xFF5F6368),
    ),
  ];

  /// Every engineering program, in display order, for the Explore shortcuts.
  static final engineeringSoftware = [
    for (final c in all)
      if (c.isEngineering) ...c.software,
  ];

  /// The category a program belongs to, if any.
  static TrainingCategory? ofSoftware(String software) =>
      all.where((c) => c.software.contains(software)).firstOrNull;

  static TrainingCategory of(String key) =>
      all.firstWhere((c) => c.key == key, orElse: () => all.last);
}
