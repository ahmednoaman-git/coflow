import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../domain/entities/entities.dart';
import '../cubit/activity_preferences_cubit.dart';
import '../cubit/activity_preferences_state.dart';
import '../widgets/widgets.dart';
import 'preference_line_section.dart';
import 'preferences_save_dock.dart';

/// Preferences, built as one experience. A living mesh of the four elements
/// sits behind a large title, each activity line gets a section of floating
/// chips, and Save rides on frosted glass at the bottom.
///
/// Every pick feeds its element's cloud, which grows and deepens, and sends a
/// ripple through the mesh from the finger. By the time the picks are saved,
/// the background is the mix.
class ActivityPreferencesBody extends StatefulWidget {
  const ActivityPreferencesBody({super.key});

  @override
  State<ActivityPreferencesBody> createState() => _ActivityPreferencesBodyState();
}

class _ActivityPreferencesBodyState extends State<ActivityPreferencesBody>
    with SingleTickerProviderStateMixin {
  late final PreferencesAtmosphere _atmosphere = PreferencesAtmosphere(vsync: this);
  final ScrollController _scroll = ScrollController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _atmosphere.animate = !MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _atmosphere.dispose();
    _scroll.dispose();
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
        PreferenceLineSection.colorsFor(context, entry.line.id).$1,
        kind: RippleKind.save,
        delay: Duration(milliseconds: 260 * i),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ActivityPreferencesCubit>();
    final colors = context.colors;
    final headerHeight = MediaQuery.paddingOf(context).top + _TopBar.height;

    return Scaffold(
      backgroundColor: colors.backgroundOne,
      // The dock floats over the content, and the body learns its height as
      // bottom padding, which SliverBottomInset spends.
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
            ),
          ),
          LogoRefreshIndicator(
            onRefresh: cubit.refresh,
            edgeOffset: headerHeight,
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    context.spacing.s24,
                    headerHeight + context.spacing.s8,
                    context.spacing.s24,
                    context.spacing.s32,
                  ),
                  sliver: const SliverToBoxAdapter(child: _Hero()),
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: context.spacing.s24),
                  sliver: SliverToBoxAdapter(child: _sections()),
                ),
                SliverToBoxAdapter(child: SizedBox(height: context.spacing.s32)),
                const SliverBottomInset(),
              ],
            ),
          ),
          Positioned(top: 0, left: 0, right: 0, child: _TopBar(scroll: _scroll)),
        ],
      ),
    );
  }

  Widget _sections() {
    return AsyncHandler<
      ActivityPreferencesCubit,
      ActivityPreferencesState,
      ActivityPreferencesEntity
    >(
      requestManagerGetter: (cubit) => cubit.preferencesManager,
      skeletonBuilder: (_) => const _Skeleton(),
      onRetry: (cubit) => cubit.refresh(),
      onBackgroundError: (context, failure) => context.showErrorSnackBar(failure.message),
      successBuilder: (context, preferences) {
        if (preferences.lines.isEmpty) {
          return EmptyStateView(
            icon: SolarIconsOutline.tuning,
            title: context.l10n.preferences_empty,
          );
        }
        return BlocSelector<ActivityPreferencesCubit, ActivityPreferencesState, Set<int>>(
          selector: (state) => state.selectedTagIds,
          builder: (context, selected) {
            var seed = 0;
            return Column(
              crossAxisAlignment: .stretch,
              spacing: context.spacing.s32,
              children: [
                for (final (i, line) in preferences.lines.indexed)
                  PreferenceLineSection(
                    line: line,
                    selectedTagIds: selected,
                    onToggle: _toggle,
                    atmosphere: _atmosphere,
                    index: i,
                    seedOffset: (seed += line.tags.length) - line.tags.length,
                  ),
              ],
            );
          },
        );
      },
    );
  }

  /// One cloud per element, sized and coloured by how much of its line is
  /// picked, then the brand's own cloud roaming the middle.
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
            vivid: Color.lerp(secondary, primary, 0.8)!,
            // Square root, so the first picks in a line already show.
            energy: tags.isEmpty ? 0 : math.sqrt(picked / tags.length),
          );
        }(),
      ElementCloud(idle: brand, vivid: brand, energy: 0.6),
    ];
  }
}

/// The large title, the first thing that comes in.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final motion = !MediaQuery.disableAnimationsOf(context);
    Widget title = Text(
      context.l10n.preferences_heroTitle,
      style: context.typography.book36.primary(context),
    );
    Widget subtitle = Text(
      context.l10n.preferences_subtitle,
      style: context.typography.book14.secondary(context),
    );
    if (motion) {
      title = title
          .animate()
          .fadeIn(duration: 420.ms, curve: Curves.easeOut)
          .moveY(begin: 22, end: 0, duration: 640.ms, curve: Curves.easeOutCubic);
      subtitle = subtitle
          .animate(delay: 100.ms)
          .fadeIn(duration: 420.ms, curve: Curves.easeOut)
          .moveY(begin: 14, end: 0, duration: 640.ms, curve: Curves.easeOutCubic);
    }

    return Column(
      crossAxisAlignment: .start,
      spacing: context.spacing.s8,
      children: [title, subtitle],
    );
  }
}

/// Back, over the mesh. Once the large title scrolls away, the bar frosts
/// over and the screen's name fades into it.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.scroll});

  final ScrollController scroll;

  static const double _padding = 8;
  static const double height = CircularButton.standardSize + _padding * 2;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;

    return ListenableBuilder(
      listenable: scroll,
      builder: (context, _) {
        final offset = scroll.hasClients ? scroll.offset : 0.0;
        final t = ((offset - 32) / 56).clamp(0.0, 1.0);

        return ClipRect(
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
                      Opacity(
                        opacity: t,
                        child: Text(
                          context.l10n.preferences_title,
                          style: context.typography.bold16.primary(context),
                          maxLines: 1,
                          overflow: .ellipsis,
                        ),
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
            ),
          ),
        );
      },
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  static const List<List<double>> _chips = [
    [72, 84, 90, 80, 96],
    [64, 90, 80, 56, 110, 84, 72],
    [92, 96],
    [44, 64, 120, 84, 40, 76],
  ];

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: context.spacing.s32,
        children: [for (final widths in _chips) PreferenceLineSectionSkeleton(chipWidths: widths)],
      ),
    );
  }
}
