import 'dart:math' as math;

import 'package:coflow_users_v2/core/core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/entities.dart';
import '../cubit/activity_preferences_cubit.dart';
import '../cubit/activity_preferences_state.dart';
import '../widgets/widgets.dart';

/// Save, on frosted glass floating over the bottom of Preferences, beside the
/// mix picked so far: a total that rolls as it changes and a bar split by line
/// colour.
///
/// Save springs up once there's a change to send. When a save lands, [onSaved]
/// gets the button's global centre so the screen can ripple out from it.
class PreferencesSaveDock extends StatelessWidget {
  const PreferencesSaveDock({super.key, required this.onSaved});

  final ValueChanged<Offset> onSaved;

  static const double _buttonHeight = 48;

  /// How much of the screen's bottom the dock covers without its "pick at
  /// least one" hint, measured from [context] above the dock (where
  /// `bottomInset` is the tab bar's). Content can be laid out against this
  /// without moving when the hint slides in.
  static double restingExtent(BuildContext context) {
    final line = TextPainter(
      text: TextSpan(
        text: '0',
        style: DefaultTextStyle.of(context).style.merge(context.typography.medium14),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final meter = line.height + context.spacing.s8 + _MixMeter._barHeight;
    line.dispose();
    return context.spacing.s8 +
        context.spacing.s12 +
        math.max(_buttonHeight, meter) +
        context.spacing.s12 +
        context.spacing.s12 +
        context.bottomInset;
  }

  @override
  Widget build(BuildContext context) {
    final (canSave, needsAPick) = context.select<ActivityPreferencesCubit, (bool, bool)>(
      (cubit) => (cubit.state.canSave, cubit.state.needsAPick),
    );
    final motion = !MediaQuery.disableAnimationsOf(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.spacing.s16,
        context.spacing.s8,
        context.spacing.s16,
        context.bottomInset + context.spacing.s12,
      ),
      child: GlassPanel(
        borderRadius: BorderRadius.circular(context.spacing.s24),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            context.spacing.s16,
            context.spacing.s12,
            context.spacing.s12,
            context.spacing.s12,
          ),
          child: Column(
            mainAxisSize: .min,
            children: [
              AnimatedSize(
                duration: motion ? const Duration(milliseconds: 280) : Duration.zero,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: needsAPick
                    ? Padding(
                        padding: EdgeInsets.only(bottom: context.spacing.s12),
                        child: Text(
                          context.l10n.preferences_pickAtLeastOne,
                          textAlign: .center,
                          style: context.typography.book13.secondary(context),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              Row(
                spacing: context.spacing.s16,
                children: [
                  const Expanded(child: _MixMeter()),
                  AnimatedScale(
                    scale: canSave ? 1 : 0.94,
                    duration: motion ? const Duration(milliseconds: 420) : Duration.zero,
                    curve: Curves.easeOutBack,
                    child:
                        AsyncHandler<
                          ActivityPreferencesCubit,
                          ActivityPreferencesState,
                          void
                        >.loadingDependent(
                          requestManagerGetter: (cubit) => cubit.saveManager,
                          onSuccess: (context, _) {
                            context.showSuccessSnackBar(context.l10n.preferences_saved);
                            final box = context.findRenderObject() as RenderBox?;
                            if (box != null && box.hasSize) {
                              onSaved(box.localToGlobal(box.size.center(Offset.zero)));
                            }
                          },
                          onError: (context, failure) => context.showErrorSnackBar(failure.message),
                          builder: (context, isSaving) => MainButton(
                            text: context.l10n.preferences_save,
                            width: 132,
                            height: _buttonHeight,
                            isLoading: isSaving,
                            isDisabled: !canSave,
                            onPressed: canSave && !isSaving
                                ? () => context.read<ActivityPreferencesCubit>().save()
                                : null,
                          ),
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The picks so far: how many, and a bar showing each line's share in its
/// colour.
class _MixMeter extends StatelessWidget {
  const _MixMeter();

  static const double _barHeight = 6;
  static const double _gap = 3;

  @override
  Widget build(BuildContext context) {
    final (lines, selected) = context
        .select<ActivityPreferencesCubit, (List<PreferenceActivityLineEntity>, Set<int>)>(
          (cubit) => (
            cubit.state.preferencesRequest.dataOrNull?.lines ?? const [],
            cubit.state.selectedTagIds,
          ),
        );
    final motion = !MediaQuery.disableAnimationsOf(context);

    final segments = [
      for (final line in lines)
        (
          color: PreferenceLinePalette.colorsFor(context, line.id).$1,
          count: line.tags.where((tag) => selected.contains(tag.id)).length,
        ),
    ];
    final total = segments.fold(0, (sum, segment) => sum + segment.count);
    final duration = motion ? const Duration(milliseconds: 520) : Duration.zero;

    return Column(
      crossAxisAlignment: .start,
      mainAxisSize: .min,
      spacing: context.spacing.s8,
      children: [
        RollingText(
          value: total,
          text: context.l10n.preferences_pickedCount(total),
          style: context.typography.medium14.primary(context),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final filled = segments.where((segment) => segment.count > 0).length;
            final room = constraints.maxWidth - _gap * (filled > 1 ? filled - 1 : 0);
            var start = 0.0;
            return Container(
              height: _barHeight,
              decoration: ShapeDecoration(
                color: context.colors.textTertiary.withValues(alpha: 0.14),
                shape: const StadiumBorder(),
              ),
              child: Stack(
                children: [
                  for (final segment in segments)
                    () {
                      final width = total == 0 ? 0.0 : room * segment.count / total;
                      final positioned = AnimatedPositionedDirectional(
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        start: start,
                        top: 0,
                        bottom: 0,
                        width: width,
                        child: DecoratedBox(
                          decoration: ShapeDecoration(
                            color: segment.color,
                            shape: const StadiumBorder(),
                          ),
                        ),
                      );
                      if (segment.count > 0) start += width + _gap;
                      return positioned;
                    }(),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
