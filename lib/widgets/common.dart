import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/categories.dart';
import '../core/theme.dart';
import '../core/utils.dart';
import '../data/providers.dart';
import '../features/trainers/trainer_profile_screen.dart';
import '../models/models.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class ErrorView extends StatelessWidget {
  const ErrorView({required this.error, required this.onRetry, super.key});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(errorText(context, error), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({
    required this.icon,
    required this.message,
    this.action,
    super.key,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: scheme.outline),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}

/// Renders an [AsyncValue] with shared loading and error states.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({
    required this.value,
    required this.onRetry,
    required this.builder,
    super.key,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return switch (value) {
      AsyncData(:final value) => builder(value),
      AsyncError(:final error) => ErrorView(error: error, onRetry: onRetry),
      _ => const LoadingView(),
    };
  }
}

/// Keeps content readable on wide screens (web / tablets).
class MaxWidth extends StatelessWidget {
  const MaxWidth({required this.child, this.width = 960, super.key});

  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

class BrandLogo extends StatelessWidget {
  const BrandLogo({this.size = 140, this.full = true, super.key});

  final double size;
  final bool full;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      full ? 'assets/images/logo.png' : 'assets/images/symbol.png',
      height: size,
      fit: BoxFit.contain,
      semanticLabel: 'GeniusWay',
    );
    if (Theme.of(context).brightness == Brightness.light) return image;
    // The logo artwork has a white background; frame it in dark mode.
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: ColoredBox(color: Colors.white, child: image),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.label, {this.color, this.icon, super.key});

  final String label;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: c),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: c, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// A program's mark (e.g. "Rv" for Revit) on a colored tile, or the
/// training field's icon for courses that are not about a program.
class SoftwareBadge extends StatelessWidget {
  const SoftwareBadge({
    required this.software,
    this.category = 'other',
    this.size = 56,
    super.key,
  });

  final String software;
  final String category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cat = TrainingCategory.of(category);
    final mark = software.isEmpty ? null : SoftwareMark.of(software);
    final color = mark?.color ?? cat.color;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color.lerp(color, Colors.white, 0.15)!, color],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.85),
          width: size * 0.04,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: size * 0.16,
            offset: Offset(0, size * 0.06),
          ),
        ],
      ),
      alignment: Alignment.center,
      padding: EdgeInsets.all(size * 0.14),
      child: mark == null
          ? Icon(cat.icon, color: Colors.white, size: size * 0.55)
          : FittedBox(
              child: Text(
                mark.code,
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 28,
                  letterSpacing: -0.5,
                ),
              ),
            ),
    );
  }
}

/// Course cover: the trainer's image if given, otherwise a branded gradient
/// with the program's badge.
class CourseCover extends StatelessWidget {
  const CourseCover({required this.course, this.height = 120, super.key});

  final Course course;
  final double height;

  @override
  Widget build(BuildContext context) {
    final cat = TrainingCategory.of(course.category);
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Brand.purple, Color.lerp(Brand.purple, cat.color, 0.7)!],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -height * 0.12,
            bottom: -height * 0.18,
            child: Icon(
              cat.icon,
              size: height * 0.8,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SoftwareBadge(
                  software: course.software,
                  category: course.category,
                  size: height * 0.46,
                ),
                if (course.software.isNotEmpty) ...[
                  SizedBox(height: height * 0.05),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        course.software,
                        maxLines: 1,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: height * 0.12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    return SizedBox(
      height: height,
      width: double.infinity,
      child: course.coverUrl.isEmpty
          ? fallback
          : Image.network(
              course.coverUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}

/// "Free" or the course price, e.g. "150 LYD".
class PricePill extends StatelessWidget {
  const PricePill(this.course, {super.key});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return course.isPaid
        ? Pill(
            l.priceLyd(course.price),
            color: const Color(0xFFB26A00),
            icon: Icons.sell_outlined,
          )
        : Pill(l.free, color: const Color(0xFF2E7D32), icon: Icons.lock_open);
  }
}

/// Localized pill for a course's training field.
class CategoryPill extends StatelessWidget {
  const CategoryPill(this.categoryKey, {super.key});

  final String categoryKey;

  @override
  Widget build(BuildContext context) {
    final cat = TrainingCategory.of(categoryKey);
    return Pill(cat.label(context.l10n), color: cat.color, icon: cat.icon);
  }
}

class CourseCard extends StatelessWidget {
  const CourseCard({
    required this.course,
    required this.onTap,
    this.progress,
    this.progressNote,
    this.trailing,
    this.showRegister = true,
    super.key,
  });

  final Course course;
  final VoidCallback onTap;

  /// 0..1 when shown in "My learning".
  final double? progress;

  /// Line under the progress bar, e.g. "6 of 10 lessons · Next: …".
  final String? progressNote;
  final Widget? trailing;

  /// Shows the "Register now" button (off on the trainer's own courses).
  final bool showRegister;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CourseCover(course: course),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Same layout on every card: price and level, then the
                    // training field, so the cards line up.
                    Row(
                      children: [
                        PricePill(course),
                        const SizedBox(width: 6),
                        Pill(
                          levelLabel(context, course.level),
                          color: Brand.gray,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CategoryPill(course.category),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(child: TrainerLink(course.trainerName)),
                        RatingBadge(courseId: course.id),
                        if (trailing != null) ...[
                          const SizedBox(width: 6),
                          trailing!,
                        ],
                      ],
                    ),
                    if (progress == null && showRegister) ...[
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonalIcon(
                          onPressed: onTap,
                          icon: const Icon(Icons.how_to_reg_rounded, size: 18),
                          label: Text(context.l10n.registerNow),
                        ),
                      ),
                    ],
                    if (progress != null) ...[
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: progress,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.l10n.progress((progress! * 100).round()),
                        style: t.labelSmall,
                      ),
                      if (progressNote != null)
                        Text(
                          progressNote!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodySmall,
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Responsive grid of course cards.
class CourseGrid extends StatelessWidget {
  const CourseGrid({
    required this.itemCount,
    required this.itemBuilder,
    super.key,
  });

  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 360,
          mainAxisExtent: 372,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    );
  }
}

Future<bool> confirmDialog(BuildContext context, String message) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.ok),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Trainer name that opens the trainer's profile page.
class TrainerLink extends StatelessWidget {
  const TrainerLink(this.name, {this.style, super.key});

  final String name;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: name.isEmpty
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TrainerProfileScreen(name: name),
              ),
            ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person_outline, size: 16),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    style ??
                    t.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                      decorationStyle: TextDecorationStyle.dotted,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Five stars, filled up to [value] (halves shown).
class StarRow extends StatelessWidget {
  const StarRow(this.value, {this.size = 18, super.key});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            value >= i
                ? Icons.star_rounded
                : value >= i - 0.5
                ? Icons.star_half_rounded
                : Icons.star_outline_rounded,
            size: size,
            color: Brand.star,
          ),
      ],
    );
  }
}

/// "★ 4.5 (12)" for a course, or "New" when it has no reviews yet.
class RatingBadge extends ConsumerWidget {
  const RatingBadge({required this.courseId, super.key});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(ratingProvider(courseId));
    if (r == null) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme.labelMedium;
    if (r.count == 0) {
      return Text(context.l10n.noRatingsYet, style: t);
    }
    return Semantics(
      label: context.l10n.starsOf5(r.average.round()),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, size: 16, color: Brand.star),
            const SizedBox(width: 2),
            Text(
              '${r.average.toStringAsFixed(1)} (${r.count})',
              style: t?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
