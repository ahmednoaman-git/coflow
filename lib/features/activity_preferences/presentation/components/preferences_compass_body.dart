import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../domain/entities/entities.dart';
import '../cubit/activity_preferences_cubit.dart';
import '../cubit/activity_preferences_state.dart';
import '../widgets/widgets.dart';
import 'preferences_compass.dart';
import 'preferences_save_dock.dart';

/// Preferences laid out as the design's compass: the four elements' tags
/// around the Coflow hub, over a living mesh of the elements' colours, with
/// Save on frosted glass at the bottom.
///
/// Every pick feeds its element's cloud, which grows and deepens, and sends a
/// ripple through the mesh from the finger. By the time the picks are saved,
/// the background is the mix.
class PreferencesCompassBody extends StatefulWidget {
  const PreferencesCompassBody({super.key});

  @override
  State<PreferencesCompassBody> createState() => _PreferencesCompassBodyState();
}

class _PreferencesCompassBodyState extends State<PreferencesCompassBody>
    with SingleTickerProviderStateMixin {
  late final PreferencesAtmosphere _atmosphere = PreferencesAtmosphere(vsync: this);
  final ValueNotifier<Offset> _meshShift = ValueNotifier(Offset.zero);
  final ValueNotifier<double> _barFrost = ValueNotifier(0);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _atmosphere.animate = !MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _atmosphere.dispose();
    _meshShift.dispose();
    _barFrost.dispose();
    super.dispose();
  }

  void _toggle(int tagId, Color accent, Offset origin) {
    final cubit = context.read<ActivityPreferencesCubit>();
    final picking = !cubit.state.selectedTagIds.contains(tagId);
    cubit.toggle(tagId);
    _atmosphere.ripple(origin, accent, kind: picking ? RippleKind.pick : RippleKind.unpick);
  }

  /// Saved: rings in the colours of the most-picked lines roll out from Save,
  /// one after another.
  void _celebrate(Offset origin) {
    final state = context.read<ActivityPreferencesCubit>().state;
    final lines = state.preferencesRequest.dataOrNull?.lines ?? const [];
    final picked = [
      for (final line in lines)
        (line: line, count: line.tags.where((tag) => state.selectedTagIds.contains(tag.id)).length),
    ].where((entry) => entry.count > 0).toList()..sort((a, b) => b.count.compareTo(a.count));

    for (final (i, entry) in picked.take(PreferencesAtmosphere.maxRipples).indexed) {
      _atmosphere.ripple(
        origin,
        PreferenceLinePalette.colorsFor(context, entry.line.id).$1,
        kind: RippleKind.save,
        delay: Duration(milliseconds: 260 * i),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // Read here, above the Scaffold, where the bottom inset is still the tab
    // bar's and not the dock's.
    final insets = EdgeInsets.only(
      top: MediaQuery.paddingOf(context).top + _CompassTopBar.height,
      bottom: PreferencesSaveDock.restingExtent(context),
    );
    final orbits = Directionality.of(context) == TextDirection.rtl
        ? [for (final orbit in CloudOrbit.compass) orbit.mirrored]
        : CloudOrbit.compass;

    return Scaffold(
      backgroundColor: colors.backgroundOne,
      // The dock floats over the compass, which pans under it.
      extendBody: true,
      bottomNavigationBar: PreferencesSaveDock(onSaved: _celebrate),
      body: Stack(
        fit: StackFit.expand,
        children: [
          BlocSelector<
            ActivityPreferencesCubit,
            ActivityPreferencesState,
            (List<PreferenceActivityLineEntity>, Set<int>)
          >(
            selector: (state) => (
              state.preferencesRequest.dataOrNull?.lines ?? const [],
              state.selectedTagIds,
            ),
            builder: (context, data) => ElementMeshBackground(
              atmosphere: _atmosphere,
              base: colors.backgroundOne,
              clouds: _clouds(context, lines: data.$1, selected: data.$2),
              orbits: orbits,
              // Each element sits on its triangle of the area between the
              // bars, and picks deepen it there rather than spreading it.
              padding: insets,
              growth: CloudGrowth.deepen,
              shift: _meshShift,
            ),
          ),
          AsyncHandler<
            ActivityPreferencesCubit,
            ActivityPreferencesState,
            ActivityPreferencesEntity
          >(
            requestManagerGetter: (cubit) => cubit.preferencesManager,
            skeletonBuilder: (_) =>
                PreferencesCompassSkeleton(atmosphere: _atmosphere, insets: insets),
            onRetry: (cubit) => cubit.refresh(),
            onBackgroundError: (context, failure) => context.showErrorSnackBar(failure.message),
            successBuilder: (context, preferences) {
              final lines = [
                for (final line in preferences.lines)
                  if (line.tags.isNotEmpty) line,
              ];
              if (lines.isEmpty) {
                return Padding(
                  padding: insets,
                  child: EmptyStateView(
                    icon: SolarIconsOutline.tuning,
                    title: context.l10n.preferences_empty,
                  ),
                );
              }
              return BlocSelector<ActivityPreferencesCubit, ActivityPreferencesState, Set<int>>(
                selector: (state) => state.selectedTagIds,
                builder: (context, selected) => PreferencesCompass(
                  lines: lines,
                  selectedTagIds: selected,
                  onToggle: _toggle,
                  atmosphere: _atmosphere,
                  insets: insets,
                  meshShift: _meshShift,
                  barFrost: _barFrost,
                ),
              );
            },
          ),
          Positioned(top: 0, left: 0, right: 0, child: _CompassTopBar(frost: _barFrost)),
        ],
      ),
    );
  }

  /// One cloud per element, weighted and coloured by how much of its line is
  /// picked (from a soft tint up to nearly the element's full colour), then
  /// the brand's own cloud in the middle.
  static List<ElementCloud> _clouds(
    BuildContext context, {
    required List<PreferenceActivityLineEntity> lines,
    required Set<int> selected,
  }) {
    final brand = context.colors.signatureBlueSecondary;
    return [
      for (final element in ActivityLineEntity.all)
        () {
          final (primary, secondary) = element.getColors(context);
          final tags = lines.where((line) => line.id == element.id).firstOrNull?.tags ?? const [];
          final picked = tags.where((tag) => selected.contains(tag.id)).length;
          return ElementCloud(
            idle: Color.lerp(secondary, primary, 0.3)!,
            vivid: Color.lerp(secondary, primary, 0.95)!,
            // Square root, so the first picks in a line already show.
            energy: tags.isEmpty ? 0 : math.sqrt(picked / tags.length),
          );
        }(),
      // A little heavier than an idle element, so the middle reads as the
      // brand's until the lines are picked.
      ElementCloud(idle: brand, vivid: brand, energy: 0.4),
    ];
  }
}

/// Back and the screen's name, as in the design, over the mesh. It frosts
/// over once tags are panned up underneath it.
class _CompassTopBar extends StatelessWidget {
  const _CompassTopBar({required this.frost});

  final ValueListenable<double> frost;

  static const double _padding = 8;
  static const double height = CircularButton.standardSize + _padding * 2;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final title = Text(
      context.l10n.preferences_title,
      style: context.typography.bold16.primary(context),
      maxLines: 1,
      overflow: .ellipsis,
    );

    return ValueListenableBuilder<double>(
      valueListenable: frost,
      builder: (context, t, child) => ClipRect(
        child: BackdropFilter(
          enabled: t > 0,
          filter: ui.ImageFilter.blur(sigmaX: 20 * t, sigmaY: 20 * t),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: PreferencesGlass.fill(context, strength: t),
              shape: Border(
                bottom: BorderSide(color: PreferencesGlass.rim(context, strength: t)),
              ),
            ),
            child: child,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          context.spacing.s16,
          top + _padding,
          context.spacing.s16,
          _padding,
        ),
        child: SizedBox(
          height: CircularButton.standardSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: CircularButton.standardSize),
                child: title,
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: MainBackButton(
                  backgroundColor: PreferencesGlass.fill(context),
                  iconColor: context.colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
