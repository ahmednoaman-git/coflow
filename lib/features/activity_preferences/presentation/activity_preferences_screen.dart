import 'package:auto_route/auto_route.dart';
import 'package:coflow_users_v2/core/core.dart';
import 'package:coflow_users_v2/features/account/presentation/cubit/cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'components/preferences_compass_body.dart';
import 'cubit/activity_preferences_cubit.dart';
import 'cubit/activity_preferences_state.dart';

/// The activity tags the customer is interested in, grouped by activity line.
@RoutePage()
class ActivityPreferencesScreen extends StatelessWidget {
  const ActivityPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The mesh runs under the status bar, light in the light theme.
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: BlocProvider(
        create: (_) => getIt<ActivityPreferencesCubit>(),
        child: BlocListener<ActivityPreferencesCubit, ActivityPreferencesState>(
          // The profile carries the picks too; keep the app-wide copy current.
          listenWhen: (previous, current) =>
              !previous.saveRequest.isSuccess && current.saveRequest.isSuccess,
          listener: (context, _) => context.read<ProfileCubit>().profileManager.refresh(),
          child: const PreferencesCompassBody(),
        ),
      ),
    );
  }
}
