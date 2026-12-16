import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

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

  static TrainingCategory of(String key) =>
      all.firstWhere((c) => c.key == key, orElse: () => all.last);
}
