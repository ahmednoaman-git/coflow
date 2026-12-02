// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:app_links/app_links.dart' as _i327;
import 'package:dio/dio.dart' as _i361;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

import '../../features/account/data/datasources/datasources.dart' as _i200;
import '../../features/account/data/datasources/profile_remote_data_source.dart'
    as _i757;
import '../../features/account/data/repositories/profile_repository_impl.dart'
    as _i761;
import '../../features/account/domain/domain.dart' as _i808;
import '../../features/account/domain/repositories/repositories.dart' as _i320;
import '../../features/account/domain/use_cases/change_password_use_case.dart'
    as _i951;
import '../../features/account/domain/use_cases/change_profile_image_use_case.dart'
    as _i243;
import '../../features/account/domain/use_cases/delete_account_use_case.dart'
    as _i371;
import '../../features/account/domain/use_cases/get_account_statistics_use_case.dart'
    as _i505;
import '../../features/account/domain/use_cases/get_nationalities_use_case.dart'
    as _i889;
import '../../features/account/domain/use_cases/get_profile_use_case.dart'
    as _i113;
import '../../features/account/domain/use_cases/update_profile_use_case.dart'
    as _i651;
import '../../features/account/domain/use_cases/use_cases.dart' as _i877;
import '../../features/account/presentation/cubit/account_info_cubit.dart'
    as _i679;
import '../../features/account/presentation/cubit/profile_cubit.dart' as _i575;
import '../../features/activity_line/data/datasources/activity_line_remote_datasource.dart'
    as _i198;
import '../../features/activity_line/data/datasources/datasources.dart'
    as _i755;
import '../../features/activity_line/data/repositories/activity_line_repository_impl.dart'
    as _i239;
import '../../features/activity_line/domain/entities/collapsed_facility_entity.dart'
    as _i721;
import '../../features/activity_line/domain/repositories/repositories.dart'
    as _i196;
import '../../features/activity_line/domain/use_cases/filter_facilities_use_case.dart'
    as _i719;
import '../../features/activity_line/domain/use_cases/get_facilities_use_case.dart'
    as _i191;
import '../../features/activity_line/domain/use_cases/use_cases.dart' as _i601;
import '../../features/activity_line/presentation/cubit/activity_line_facilities_cubit.dart'
    as _i803;
import '../../features/activity_preferences/data/datasources/activity_preferences_remote_data_source.dart'
    as _i649;
import '../../features/activity_preferences/data/datasources/datasources.dart'
    as _i96;
import '../../features/activity_preferences/data/repositories/activity_preferences_repository_impl.dart'
    as _i281;
import '../../features/activity_preferences/domain/repositories/repositories.dart'
    as _i320;
import '../../features/activity_preferences/domain/use_cases/get_activity_preferences_use_case.dart'
    as _i139;
import '../../features/activity_preferences/domain/use_cases/save_activity_preferences_use_case.dart'
    as _i771;
import '../../features/activity_preferences/domain/use_cases/use_cases.dart'
    as _i227;
import '../../features/activity_preferences/presentation/cubit/activity_preferences_cubit.dart'
    as _i341;
import '../../features/app_info/data/datasources/app_info_remote_data_source.dart'
    as _i685;
import '../../features/app_info/data/datasources/datasources.dart' as _i157;
import '../../features/app_info/data/repositories/app_info_repository_impl.dart'
    as _i243;
import '../../features/app_info/domain/repositories/repositories.dart' as _i741;
import '../../features/app_info/domain/use_cases/get_app_faqs_use_case.dart'
    as _i99;
import '../../features/app_info/domain/use_cases/get_app_info_use_case.dart'
    as _i596;
import '../../features/app_info/domain/use_cases/use_cases.dart' as _i680;
import '../../features/app_info/presentation/cubit/app_faq_cubit.dart' as _i66;
import '../../features/app_info/presentation/cubit/app_info_cubit.dart'
    as _i884;
import '../../features/authentication/data/datasources/auth_remote_datasource.dart'
    as _i14;
import '../../features/authentication/data/datasources/datasources.dart'
    as _i748;
import '../../features/authentication/data/repositories/authentication_repository_impl.dart'
    as _i195;
import '../../features/authentication/domain/domain.dart' as _i22;
import '../../features/authentication/domain/repositories/repositories.dart'
    as _i625;
import '../../features/authentication/domain/use_cases/login_use_case.dart'
    as _i146;
import '../../features/authentication/domain/use_cases/logout_use_case.dart'
    as _i168;
import '../../features/authentication/domain/use_cases/register_use_case.dart'
    as _i150;
import '../../features/authentication/domain/use_cases/resend_otp_use_case.dart'
    as _i460;
import '../../features/authentication/domain/use_cases/send_otp_use_case.dart'
    as _i339;
import '../../features/authentication/domain/use_cases/use_cases.dart' as _i106;
import '../../features/authentication/domain/use_cases/verify_otp_use_case.dart'
    as _i121;
import '../../features/authentication/presentation/state/login_cubit.dart'
    as _i1017;
import '../../features/authentication/presentation/state/register_cubit.dart'
    as _i1040;
import '../../features/calendar/data/datasources/datasources.dart' as _i448;
import '../../features/calendar/data/datasources/reservation_details_stub_data_source.dart'
    as _i2;
import '../../features/calendar/data/datasources/reservation_remote_data_source.dart'
    as _i466;
import '../../features/calendar/data/datasources/reservation_stub_data_source.dart'
    as _i844;
import '../../features/calendar/data/repositories/reservation_repository_impl.dart'
    as _i913;
import '../../features/calendar/domain/entities/entities.dart' as _i982;
import '../../features/calendar/domain/repositories/repositories.dart' as _i176;
import '../../features/calendar/domain/use_cases/get_reservation_details_use_case.dart'
    as _i243;
import '../../features/calendar/domain/use_cases/get_reservations_use_case.dart'
    as _i399;
import '../../features/calendar/domain/use_cases/use_cases.dart' as _i631;
import '../../features/calendar/domain/use_cases/withdraw_reservation_use_case.dart'
    as _i551;
import '../../features/calendar/presentation/cubit/calendar_cubit.dart'
    as _i131;
import '../../features/calendar/presentation/cubit/reservation_details_cubit.dart'
    as _i396;
import '../../features/facility/data/datasources/datasources.dart' as _i163;
import '../../features/facility/data/datasources/facility_calendar_remote_data_source.dart'
    as _i275;
import '../../features/facility/data/datasources/facility_remote_data_source.dart'
    as _i283;
import '../../features/facility/data/datasources/facility_schedule_stub_data_source.dart'
    as _i1056;
import '../../features/facility/data/datasources/facility_session_details_stub_data_source.dart'
    as _i84;
import '../../features/facility/data/repositories/facility_repository_impl.dart'
    as _i85;
import '../../features/facility/domain/entities/entities.dart' as _i264;
import '../../features/facility/domain/enums/enums.dart' as _i22;
import '../../features/facility/domain/events/events.dart' as _i463;
import '../../features/facility/domain/events/facility_save_events.dart'
    as _i735;
import '../../features/facility/domain/repositories/repositories.dart' as _i181;
import '../../features/facility/domain/use_cases/get_facility_faqs_use_case.dart'
    as _i1043;
import '../../features/facility/domain/use_cases/get_facility_profile_use_case.dart'
    as _i587;
import '../../features/facility/domain/use_cases/get_facility_promotion_details_use_case.dart'
    as _i27;
import '../../features/facility/domain/use_cases/get_facility_promotions_use_case.dart'
    as _i480;
import '../../features/facility/domain/use_cases/get_facility_service_details_use_case.dart'
    as _i654;
import '../../features/facility/domain/use_cases/get_facility_services_use_case.dart'
    as _i677;
import '../../features/facility/domain/use_cases/get_facility_session_details_use_case.dart'
    as _i418;
import '../../features/facility/domain/use_cases/get_facility_sessions_use_case.dart'
    as _i1068;
import '../../features/facility/domain/use_cases/get_facility_ticket_details_use_case.dart'
    as _i631;
import '../../features/facility/domain/use_cases/get_facility_tickets_use_case.dart'
    as _i611;
import '../../features/facility/domain/use_cases/get_facility_weekly_schedule_use_case.dart'
    as _i362;
import '../../features/facility/domain/use_cases/toggle_facility_save_use_case.dart'
    as _i301;
import '../../features/facility/domain/use_cases/toggle_facility_tracking_use_case.dart'
    as _i222;
import '../../features/facility/domain/use_cases/update_session_reservation_use_case.dart'
    as _i365;
import '../../features/facility/domain/use_cases/use_cases.dart' as _i312;
import '../../features/facility/presentation/cubit/facility_details_cubit.dart'
    as _i453;
import '../../features/facility/presentation/cubit/facility_faq_cubit.dart'
    as _i890;
import '../../features/facility/presentation/cubit/facility_schedule_config.dart'
    as _i674;
import '../../features/facility/presentation/cubit/facility_schedule_cubit.dart'
    as _i322;
import '../../features/facility/presentation/cubit/promotion_details_cubit.dart'
    as _i425;
import '../../features/facility/presentation/cubit/service_details_cubit.dart'
    as _i624;
import '../../features/facility/presentation/cubit/session_details_cubit.dart'
    as _i507;
import '../../features/facility/presentation/cubit/ticket_details_cubit.dart'
    as _i134;
import '../../features/home/data/datasources/datasources.dart' as _i1067;
import '../../features/home/data/datasources/home_remote_datasource.dart'
    as _i278;
import '../../features/home/data/repositories/home_repository_impl.dart'
    as _i76;
import '../../features/home/domain/repositories/home_repository.dart' as _i0;
import '../../features/home/domain/use_cases/get_home_use_case.dart' as _i261;
import '../../features/home/presentation/cubit/home_cubit.dart' as _i9;
import '../../features/my_purchases/data/datasources/datasources.dart' as _i953;
import '../../features/my_purchases/data/datasources/user_purchases_remote_data_source.dart'
    as _i754;
import '../../features/my_purchases/data/repositories/user_purchases_repository_impl.dart'
    as _i694;
import '../../features/my_purchases/domain/domain.dart' as _i721;
import '../../features/my_purchases/domain/repositories/repositories.dart'
    as _i399;
import '../../features/my_purchases/domain/use_cases/cancel_user_purchase_use_case.dart'
    as _i963;
import '../../features/my_purchases/domain/use_cases/get_user_purchase_use_case.dart'
    as _i771;
import '../../features/my_purchases/domain/use_cases/get_user_purchases_use_case.dart'
    as _i10;
import '../../features/my_purchases/presentation/cubit/user_purchase_details_cubit.dart'
    as _i157;
import '../../features/my_purchases/presentation/cubit/user_purchases_cubit.dart'
    as _i282;
import '../../features/notifications/data/datasources/datasources.dart'
    as _i179;
import '../../features/notifications/data/datasources/notifications_local_data_source.dart'
    as _i1034;
import '../../features/notifications/data/datasources/notifications_remote_data_source.dart'
    as _i951;
import '../../features/notifications/data/repositories/notifications_repository_impl.dart'
    as _i201;
import '../../features/notifications/domain/repositories/repositories.dart'
    as _i54;
import '../../features/notifications/domain/use_cases/get_notifications_use_case.dart'
    as _i139;
import '../../features/notifications/domain/use_cases/has_unseen_notifications_use_case.dart'
    as _i752;
import '../../features/notifications/domain/use_cases/mark_notifications_seen_use_case.dart'
    as _i603;
import '../../features/notifications/domain/use_cases/use_cases.dart' as _i838;
import '../../features/notifications/presentation/cubit/notifications_cubit.dart'
    as _i405;
import '../../features/purchase/data/datasources/datasources.dart' as _i857;
import '../../features/purchase/data/datasources/purchase_remote_data_source.dart'
    as _i377;
import '../../features/purchase/data/repositories/coupon_repository_impl.dart'
    as _i298;
import '../../features/purchase/data/repositories/purchase_repository_impl.dart'
    as _i254;
import '../../features/purchase/domain/domain.dart' as _i692;
import '../../features/purchase/domain/repositories/repositories.dart' as _i463;
import '../../features/purchase/domain/use_cases/get_purchase_coupons_use_case.dart'
    as _i291;
import '../../features/purchase/domain/use_cases/get_purchase_quote_use_case.dart'
    as _i254;
import '../../features/purchase/domain/use_cases/submit_purchase_use_case.dart'
    as _i134;
import '../../features/purchase/presentation/cubit/promotion_purchase_args.dart'
    as _i570;
import '../../features/purchase/presentation/cubit/promotion_purchase_cubit.dart'
    as _i385;
import '../../features/purchase/presentation/cubit/ticket_purchase_args.dart'
    as _i550;
import '../../features/purchase/presentation/cubit/ticket_purchase_cubit.dart'
    as _i14;
import '../../features/saved_profiles/data/datasources/datasources.dart'
    as _i1021;
import '../../features/saved_profiles/data/datasources/saved_profiles_remote_data_source.dart'
    as _i1050;
import '../../features/saved_profiles/data/repositories/saved_profiles_repository_impl.dart'
    as _i347;
import '../../features/saved_profiles/domain/repositories/repositories.dart'
    as _i179;
import '../../features/saved_profiles/domain/use_cases/get_saved_profiles_use_case.dart'
    as _i657;
import '../../features/saved_profiles/domain/use_cases/use_cases.dart' as _i551;
import '../../features/saved_profiles/presentation/cubit/saved_profiles_cubit.dart'
    as _i529;
import '../../features/search/data/data.dart' as _i461;
import '../../features/search/data/datasources/search_remote_data_source.dart'
    as _i280;
import '../../features/search/data/repositories/search_repository_impl.dart'
    as _i1017;
import '../../features/search/domain/domain.dart' as _i686;
import '../../features/search/domain/repositories/repositories.dart' as _i226;
import '../../features/search/domain/use_cases/search_businesses_use_case.dart'
    as _i917;
import '../../features/search/domain/use_cases/search_instructors_use_case.dart'
    as _i665;
import '../../features/search/domain/use_cases/search_services_use_case.dart'
    as _i397;
import '../../features/search/presentation/cubit/search_cubit.dart' as _i341;
import '../../features/splash/presentation/state/splash_cubit.dart' as _i315;
import '../../features/support/data/datasources/datasources.dart' as _i598;
import '../../features/support/data/datasources/support_remote_data_source.dart'
    as _i464;
import '../../features/support/data/repositories/support_repository_impl.dart'
    as _i387;
import '../../features/support/domain/repositories/repositories.dart' as _i678;
import '../../features/support/domain/use_cases/create_support_request_use_case.dart'
    as _i802;
import '../../features/support/domain/use_cases/get_support_requests_use_case.dart'
    as _i471;
import '../../features/support/domain/use_cases/use_cases.dart' as _i866;
import '../../features/support/presentation/cubit/support_requests_cubit.dart'
    as _i41;
import '../caching/cache_client.dart' as _i1035;
import '../core.dart' as _i351;
import '../data/auth/auth_state_manager.dart' as _i224;
import '../data/locations/datasources/datasources.dart' as _i276;
import '../data/locations/datasources/locations_remote_datasource.dart' as _i34;
import '../data/locations/locations_repository_impl.dart' as _i522;
import '../deep_links/deep_link_service.dart' as _i479;
import '../domain/repositories/locations_repository.dart' as _i222;
import '../domain/use_cases/get_locations_use_case.dart' as _i913;
import '../l10n/localization_cubit/localization_cubit.dart' as _i724;
import '../l10n/localization_manager.dart' as _i128;
import '../network/dio_client.dart' as _i667;
import '../network/interceptors/auth_interceptor.dart' as _i745;
import 'register_module.dart' as _i291;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.sharedPreferences,
      preResolve: true,
    );
    await gh.lazySingletonAsync<_i1035.CacheClient>(() {
      final i = _i1035.CacheClient();
      return i.init().then((_) => i);
    }, preResolve: true);
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => registerModule.secureStorage,
    );
    gh.lazySingleton<_i327.AppLinks>(() => registerModule.appLinks);
    gh.lazySingleton<_i719.FilterFacilitiesUseCase>(
      () => const _i719.FilterFacilitiesUseCase(),
    );
    gh.lazySingleton<_i2.ReservationDetailsStubDataSource>(
      () => _i2.ReservationDetailsStubDataSource(),
    );
    gh.lazySingleton<_i844.ReservationStubDataSource>(
      () => _i844.ReservationStubDataSource(),
    );
    gh.lazySingleton<_i1056.FacilityScheduleStubDataSource>(
      () => _i1056.FacilityScheduleStubDataSource(),
    );
    gh.lazySingleton<_i84.FacilitySessionDetailsStubDataSource>(
      () => _i84.FacilitySessionDetailsStubDataSource(),
    );
    gh.lazySingleton<_i735.FacilitySaveEvents>(
      () => _i735.FacilitySaveEvents(),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i479.DeepLinkService>(
      () => _i479.DeepLinkService(gh<_i327.AppLinks>()),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i128.LocalizationManager>(
      () => _i128.LocalizationManager(gh<_i460.SharedPreferences>()),
    );
    await gh.lazySingletonAsync<_i224.AuthStateManager>(() {
      final i = _i224.AuthStateManager(gh<_i1035.CacheClient>());
      return i.init().then((_) => i);
    }, preResolve: true);
    gh.factory<_i745.AuthInterceptor>(
      () => _i745.AuthInterceptor(gh<_i224.AuthStateManager>()),
    );
    gh.factory<_i315.SplashCubit>(
      () => _i315.SplashCubit(gh<_i224.AuthStateManager>()),
    );
    gh.lazySingleton<_i667.DioClient>(
      () => registerModule.dioClient(gh<_i745.AuthInterceptor>()),
    );
    gh.singleton<_i724.LocalizationCubit>(
      () => _i724.LocalizationCubit(gh<_i128.LocalizationManager>()),
    );
    gh.lazySingleton<_i34.LocationsRemoteDataSource>(
      () => _i34.LocationsRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i757.ProfileRemoteDataSource>(
      () => _i757.ProfileRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i198.ActivityLineRemoteDataSource>(
      () => _i198.ActivityLineRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i649.ActivityPreferencesRemoteDataSource>(
      () => _i649.ActivityPreferencesRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i685.AppInfoRemoteDataSource>(
      () => _i685.AppInfoRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i14.AuthRemoteDataSource>(
      () => _i14.AuthRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i283.FacilityRemoteDataSource>(
      () => _i283.FacilityRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i278.HomeRemoteDataSource>(
      () => _i278.HomeRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i754.UserPurchasesRemoteDataSource>(
      () => _i754.UserPurchasesRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i951.NotificationsRemoteDataSource>(
      () => _i951.NotificationsRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i377.PurchaseRemoteDataSource>(
      () => _i377.PurchaseRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i1050.SavedProfilesRemoteDataSource>(
      () => _i1050.SavedProfilesRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i280.SearchRemoteDataSource>(
      () => _i280.SearchRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i464.SupportRemoteDataSource>(
      () => _i464.SupportRemoteDataSource(gh<_i351.DioClient>()),
    );
    gh.lazySingleton<_i179.SavedProfilesRepository>(
      () => _i347.SavedProfilesRepositoryImpl(
        gh<_i1021.SavedProfilesRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i625.AuthenticationRepository>(
      () => _i195.AuthenticationRepositoryImpl(
        gh<_i748.AuthRemoteDataSource>(),
        gh<_i351.AuthStateManager>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.dio(gh<_i667.DioClient>()),
    );
    gh.lazySingleton<_i0.HomeRepository>(
      () => _i76.HomeRepositoryImpl(gh<_i1067.HomeRemoteDataSource>()),
    );
    gh.lazySingleton<_i275.FacilityCalendarRemoteDataSource>(
      () => _i275.FacilityCalendarRemoteDataSource(
        gh<_i351.DioClient>(),
        gh<_i351.AuthStateManager>(),
      ),
    );
    gh.lazySingleton<_i399.UserPurchasesRepository>(
      () => _i694.UserPurchasesRepositoryImpl(
        gh<_i953.UserPurchasesRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i196.ActivityLineRepository>(
      () => _i239.ActivityLineRepositoryImpl(
        gh<_i755.ActivityLineRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i657.GetSavedProfilesUseCase>(
      () => _i657.GetSavedProfilesUseCase(gh<_i179.SavedProfilesRepository>()),
    );
    gh.lazySingleton<_i678.SupportRepository>(
      () => _i387.SupportRepositoryImpl(gh<_i598.SupportRemoteDataSource>()),
    );
    gh.lazySingleton<_i191.GetFacilitiesUseCase>(
      () => _i191.GetFacilitiesUseCase(gh<_i196.ActivityLineRepository>()),
    );
    gh.lazySingleton<_i802.CreateSupportRequestUseCase>(
      () => _i802.CreateSupportRequestUseCase(gh<_i678.SupportRepository>()),
    );
    gh.lazySingleton<_i471.GetSupportRequestsUseCase>(
      () => _i471.GetSupportRequestsUseCase(gh<_i678.SupportRepository>()),
    );
    gh.lazySingleton<_i146.LoginUseCase>(
      () => _i146.LoginUseCase(gh<_i625.AuthenticationRepository>()),
    );
    gh.lazySingleton<_i168.LogoutUseCase>(
      () => _i168.LogoutUseCase(gh<_i625.AuthenticationRepository>()),
    );
    gh.lazySingleton<_i150.RegisterUseCase>(
      () => _i150.RegisterUseCase(gh<_i625.AuthenticationRepository>()),
    );
    gh.lazySingleton<_i460.ResendOtpUseCase>(
      () => _i460.ResendOtpUseCase(gh<_i625.AuthenticationRepository>()),
    );
    gh.lazySingleton<_i339.SendOtpUseCase>(
      () => _i339.SendOtpUseCase(gh<_i625.AuthenticationRepository>()),
    );
    gh.lazySingleton<_i121.VerifyOtpUseCase>(
      () => _i121.VerifyOtpUseCase(gh<_i625.AuthenticationRepository>()),
    );
    gh.lazySingleton<_i320.ProfileRepository>(
      () => _i761.ProfileRepositoryImpl(
        gh<_i200.ProfileRemoteDataSource>(),
        gh<_i351.AuthStateManager>(),
      ),
    );
    gh.lazySingleton<_i692.PurchaseRepository>(
      () => _i254.PurchaseRepositoryImpl(gh<_i857.PurchaseRemoteDataSource>()),
    );
    gh.lazySingleton<_i320.ActivityPreferencesRepository>(
      () => _i281.ActivityPreferencesRepositoryImpl(
        gh<_i96.ActivityPreferencesRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i1034.NotificationsLocalDataSource>(
      () => _i1034.NotificationsLocalDataSource(
        gh<_i351.CacheClient>(),
        gh<_i351.AuthStateManager>(),
      ),
    );
    gh.lazySingleton<_i463.CouponRepository>(
      () => _i298.CouponRepositoryImpl(gh<_i857.PurchaseRemoteDataSource>()),
    );
    gh.lazySingleton<_i686.SearchRepository>(
      () => _i1017.SearchRepositoryImpl(gh<_i461.SearchRemoteDataSource>()),
    );
    gh.lazySingleton<_i181.FacilityRepository>(
      () => _i85.FacilityRepositoryImpl(
        gh<_i163.FacilityRemoteDataSource>(),
        gh<_i163.FacilityCalendarRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i771.SaveActivityPreferencesUseCase>(
      () => _i771.SaveActivityPreferencesUseCase(
        gh<_i320.ActivityPreferencesRepository>(),
      ),
    );
    gh.lazySingleton<_i466.ReservationRemoteDataSource>(
      () => _i466.ReservationRemoteDataSource(
        gh<_i351.DioClient>(),
        gh<_i163.FacilityCalendarRemoteDataSource>(),
      ),
    );
    gh.lazySingleton<_i741.AppInfoRepository>(
      () => _i243.AppInfoRepositoryImpl(gh<_i157.AppInfoRemoteDataSource>()),
    );
    gh.lazySingleton<_i963.CancelUserPurchaseUseCase>(
      () =>
          _i963.CancelUserPurchaseUseCase(gh<_i399.UserPurchasesRepository>()),
    );
    gh.lazySingleton<_i771.GetUserPurchaseUseCase>(
      () => _i771.GetUserPurchaseUseCase(gh<_i399.UserPurchasesRepository>()),
    );
    gh.lazySingleton<_i10.GetUserPurchasesUseCase>(
      () => _i10.GetUserPurchasesUseCase(gh<_i399.UserPurchasesRepository>()),
    );
    gh.factory<_i1040.RegisterCubit>(
      () => _i1040.RegisterCubit(
        gh<_i22.RegisterUseCase>(),
        gh<_i22.SendOtpUseCase>(),
        gh<_i22.VerifyOtpUseCase>(),
      ),
    );
    gh.lazySingleton<_i917.SearchBusinessesUseCase>(
      () => _i917.SearchBusinessesUseCase(gh<_i226.SearchRepository>()),
    );
    gh.lazySingleton<_i665.SearchInstructorsUseCase>(
      () => _i665.SearchInstructorsUseCase(gh<_i226.SearchRepository>()),
    );
    gh.lazySingleton<_i397.SearchServicesUseCase>(
      () => _i397.SearchServicesUseCase(gh<_i226.SearchRepository>()),
    );
    gh.factory<_i1017.LoginCubit>(
      () => _i1017.LoginCubit(gh<_i22.LoginUseCase>()),
    );
    gh.lazySingleton<_i951.ChangePasswordUseCase>(
      () => _i951.ChangePasswordUseCase(gh<_i320.ProfileRepository>()),
    );
    gh.lazySingleton<_i243.ChangeProfileImageUseCase>(
      () => _i243.ChangeProfileImageUseCase(gh<_i320.ProfileRepository>()),
    );
    gh.lazySingleton<_i371.DeleteAccountUseCase>(
      () => _i371.DeleteAccountUseCase(gh<_i320.ProfileRepository>()),
    );
    gh.lazySingleton<_i505.GetAccountStatisticsUseCase>(
      () => _i505.GetAccountStatisticsUseCase(gh<_i320.ProfileRepository>()),
    );
    gh.lazySingleton<_i889.GetNationalitiesUseCase>(
      () => _i889.GetNationalitiesUseCase(gh<_i320.ProfileRepository>()),
    );
    gh.lazySingleton<_i113.GetProfileUseCase>(
      () => _i113.GetProfileUseCase(gh<_i320.ProfileRepository>()),
    );
    gh.lazySingleton<_i651.UpdateProfileUseCase>(
      () => _i651.UpdateProfileUseCase(gh<_i320.ProfileRepository>()),
    );
    gh.lazySingleton<_i222.LocationsRepository>(
      () =>
          _i522.LocationsRepositoryImpl(gh<_i276.LocationsRemoteDataSource>()),
    );
    gh.lazySingleton<_i261.GetHomeUseCase>(
      () => _i261.GetHomeUseCase(gh<_i0.HomeRepository>()),
    );
    gh.lazySingleton<_i1043.GetFacilityFaqsUseCase>(
      () => _i1043.GetFacilityFaqsUseCase(gh<_i181.FacilityRepository>()),
    );
    gh.lazySingleton<_i587.GetFacilityProfileUseCase>(
      () => _i587.GetFacilityProfileUseCase(gh<_i181.FacilityRepository>()),
    );
    gh.lazySingleton<_i27.GetFacilityPromotionDetailsUseCase>(
      () => _i27.GetFacilityPromotionDetailsUseCase(
        gh<_i181.FacilityRepository>(),
      ),
    );
    gh.lazySingleton<_i480.GetFacilityPromotionsUseCase>(
      () => _i480.GetFacilityPromotionsUseCase(gh<_i181.FacilityRepository>()),
    );
    gh.lazySingleton<_i654.GetFacilityServiceDetailsUseCase>(
      () => _i654.GetFacilityServiceDetailsUseCase(
        gh<_i181.FacilityRepository>(),
      ),
    );
    gh.lazySingleton<_i677.GetFacilityServicesUseCase>(
      () => _i677.GetFacilityServicesUseCase(gh<_i181.FacilityRepository>()),
    );
    gh.lazySingleton<_i418.GetFacilitySessionDetailsUseCase>(
      () => _i418.GetFacilitySessionDetailsUseCase(
        gh<_i181.FacilityRepository>(),
      ),
    );
    gh.lazySingleton<_i1068.GetFacilitySessionsUseCase>(
      () => _i1068.GetFacilitySessionsUseCase(gh<_i181.FacilityRepository>()),
    );
    gh.lazySingleton<_i631.GetFacilityTicketDetailsUseCase>(
      () =>
          _i631.GetFacilityTicketDetailsUseCase(gh<_i181.FacilityRepository>()),
    );
    gh.lazySingleton<_i611.GetFacilityTicketsUseCase>(
      () => _i611.GetFacilityTicketsUseCase(gh<_i181.FacilityRepository>()),
    );
    gh.lazySingleton<_i362.GetFacilityWeeklyScheduleUseCase>(
      () => _i362.GetFacilityWeeklyScheduleUseCase(
        gh<_i181.FacilityRepository>(),
      ),
    );
    gh.lazySingleton<_i301.ToggleFacilitySaveUseCase>(
      () => _i301.ToggleFacilitySaveUseCase(gh<_i181.FacilityRepository>()),
    );
    gh.lazySingleton<_i222.ToggleFacilityTrackingUseCase>(
      () => _i222.ToggleFacilityTrackingUseCase(gh<_i181.FacilityRepository>()),
    );
    gh.lazySingleton<_i365.UpdateSessionReservationUseCase>(
      () =>
          _i365.UpdateSessionReservationUseCase(gh<_i181.FacilityRepository>()),
    );
    gh.factory<_i41.SupportRequestsCubit>(
      () => _i41.SupportRequestsCubit(
        gh<_i866.GetSupportRequestsUseCase>(),
        gh<_i866.CreateSupportRequestUseCase>(),
      ),
    );
    gh.lazySingleton<_i99.GetAppFaqsUseCase>(
      () => _i99.GetAppFaqsUseCase(gh<_i741.AppInfoRepository>()),
    );
    gh.lazySingleton<_i596.GetAppInfoUseCase>(
      () => _i596.GetAppInfoUseCase(gh<_i741.AppInfoRepository>()),
    );
    gh.factoryParam<
      _i322.FacilityScheduleCubit,
      int,
      _i674.FacilityScheduleConfig
    >(
      (_facilityId, config) => _i322.FacilityScheduleCubit(
        gh<_i312.GetFacilitySessionsUseCase>(),
        gh<_i312.GetFacilityWeeklyScheduleUseCase>(),
        _facilityId,
        config,
      ),
    );
    gh.factory<_i575.ProfileCubit>(
      () => _i575.ProfileCubit(
        gh<_i877.GetProfileUseCase>(),
        gh<_i106.LogoutUseCase>(),
        gh<_i877.GetAccountStatisticsUseCase>(),
      ),
    );
    gh.factory<_i679.AccountInfoCubit>(
      () => _i679.AccountInfoCubit(
        gh<_i808.UpdateProfileUseCase>(),
        gh<_i808.ChangeProfileImageUseCase>(),
        gh<_i808.ChangePasswordUseCase>(),
        gh<_i808.GetNationalitiesUseCase>(),
        gh<_i808.DeleteAccountUseCase>(),
      ),
    );
    gh.lazySingleton<_i139.GetActivityPreferencesUseCase>(
      () => _i139.GetActivityPreferencesUseCase(
        gh<_i320.ActivityPreferencesRepository>(),
        gh<_i877.GetProfileUseCase>(),
      ),
    );
    gh.lazySingleton<_i54.NotificationsRepository>(
      () => _i201.NotificationsRepositoryImpl(
        gh<_i179.NotificationsRemoteDataSource>(),
        gh<_i179.NotificationsLocalDataSource>(),
      ),
    );
    gh.lazySingleton<_i291.GetPurchaseCouponsUseCase>(
      () => _i291.GetPurchaseCouponsUseCase(gh<_i463.CouponRepository>()),
    );
    gh.lazySingleton<_i254.GetPurchaseQuoteUseCase>(
      () => _i254.GetPurchaseQuoteUseCase(gh<_i463.PurchaseRepository>()),
    );
    gh.lazySingleton<_i134.SubmitPurchaseUseCase>(
      () => _i134.SubmitPurchaseUseCase(gh<_i463.PurchaseRepository>()),
    );
    gh.factoryParam<
      _i385.PromotionPurchaseCubit,
      _i570.PromotionPurchaseArgs,
      dynamic
    >(
      (args, _) => _i385.PromotionPurchaseCubit(
        gh<_i692.GetPurchaseCouponsUseCase>(),
        gh<_i692.GetPurchaseQuoteUseCase>(),
        gh<_i692.SubmitPurchaseUseCase>(),
        args,
      ),
    );
    gh.lazySingleton<_i913.GetLocationsUseCase>(
      () => _i913.GetLocationsUseCase(gh<_i222.LocationsRepository>()),
    );
    gh.factoryParam<_i624.ServiceDetailsCubit, int, _i22.FacilityServiceType>(
      (serviceId, type) => _i624.ServiceDetailsCubit(
        gh<_i312.GetFacilityServiceDetailsUseCase>(),
        serviceId,
        type,
      ),
    );
    gh.factory<_i341.SearchCubit>(
      () => _i341.SearchCubit(
        gh<_i686.SearchBusinessesUseCase>(),
        gh<_i686.SearchInstructorsUseCase>(),
        gh<_i686.SearchServicesUseCase>(),
      ),
    );
    gh.factory<_i884.AppInfoCubit>(
      () => _i884.AppInfoCubit(gh<_i680.GetAppInfoUseCase>()),
    );
    gh.factoryParam<
      _i157.UserPurchaseDetailsCubit,
      _i721.UserPurchaseEntity,
      dynamic
    >(
      (purchase, _) => _i157.UserPurchaseDetailsCubit(
        gh<_i721.GetUserPurchaseUseCase>(),
        gh<_i721.CancelUserPurchaseUseCase>(),
        purchase,
      ),
    );
    gh.factoryParam<_i425.PromotionDetailsCubit, int, dynamic>(
      (promotionId, _) => _i425.PromotionDetailsCubit(
        gh<_i312.GetFacilityPromotionDetailsUseCase>(),
        promotionId,
      ),
    );
    gh.factoryParam<
      _i507.SessionDetailsCubit,
      _i264.FacilitySessionEntity,
      dynamic
    >(
      (session, _) => _i507.SessionDetailsCubit(
        gh<_i312.GetFacilitySessionDetailsUseCase>(),
        gh<_i312.UpdateSessionReservationUseCase>(),
        session,
      ),
    );
    gh.factoryParam<_i134.TicketDetailsCubit, int, dynamic>(
      (ticketId, _) => _i134.TicketDetailsCubit(
        gh<_i312.GetFacilityTicketDetailsUseCase>(),
        ticketId,
      ),
    );
    gh.factoryParam<
      _i803.ActivityLineFacilitiesCubit,
      _i351.ActivityLineEntity,
      _i351.SelectedLocation?
    >(
      (activityLine, initialLocation) => _i803.ActivityLineFacilitiesCubit(
        gh<_i601.GetFacilitiesUseCase>(),
        gh<_i351.GetLocationsUseCase>(),
        activityLine,
        initialLocation,
      ),
    );
    gh.lazySingleton<_i176.ReservationRepository>(
      () => _i913.ReservationRepositoryImpl(
        gh<_i448.ReservationRemoteDataSource>(),
      ),
    );
    gh.factoryParam<
      _i14.TicketPurchaseCubit,
      _i550.TicketPurchaseArgs,
      dynamic
    >(
      (args, _) => _i14.TicketPurchaseCubit(
        gh<_i692.GetPurchaseCouponsUseCase>(),
        gh<_i692.GetPurchaseQuoteUseCase>(),
        gh<_i692.SubmitPurchaseUseCase>(),
        args,
      ),
    );
    gh.factoryParam<
      _i282.UserPurchasesCubit,
      _i721.UserPurchaseCategory,
      dynamic
    >(
      (category, _) => _i282.UserPurchasesCubit(
        gh<_i721.GetUserPurchasesUseCase>(),
        category,
      ),
    );
    gh.factoryParam<
      _i453.FacilityDetailsCubit,
      _i721.CollapsedFacilityEntity,
      bool?
    >(
      (facility, isPreview) => _i453.FacilityDetailsCubit(
        gh<_i312.GetFacilityProfileUseCase>(),
        gh<_i312.GetFacilityTicketsUseCase>(),
        gh<_i312.GetFacilityPromotionsUseCase>(),
        gh<_i312.GetFacilityServicesUseCase>(),
        gh<_i312.ToggleFacilitySaveUseCase>(),
        gh<_i463.FacilitySaveEvents>(),
        facility,
        isPreview,
      ),
    );
    gh.factory<_i66.AppFaqCubit>(
      () => _i66.AppFaqCubit(gh<_i680.GetAppFaqsUseCase>()),
    );
    gh.factory<_i529.SavedProfilesCubit>(
      () => _i529.SavedProfilesCubit(
        gh<_i551.GetSavedProfilesUseCase>(),
        gh<_i312.ToggleFacilitySaveUseCase>(),
        gh<_i312.ToggleFacilityTrackingUseCase>(),
        gh<_i463.FacilitySaveEvents>(),
      ),
    );
    gh.factoryParam<_i890.FacilityFaqCubit, int, dynamic>(
      (facilityId, _) => _i890.FacilityFaqCubit(
        gh<_i312.GetFacilityFaqsUseCase>(),
        facilityId,
      ),
    );
    gh.lazySingleton<_i243.GetReservationDetailsUseCase>(
      () =>
          _i243.GetReservationDetailsUseCase(gh<_i176.ReservationRepository>()),
    );
    gh.lazySingleton<_i399.GetReservationsUseCase>(
      () => _i399.GetReservationsUseCase(gh<_i176.ReservationRepository>()),
    );
    gh.lazySingleton<_i551.WithdrawReservationUseCase>(
      () => _i551.WithdrawReservationUseCase(gh<_i176.ReservationRepository>()),
    );
    gh.factory<_i341.ActivityPreferencesCubit>(
      () => _i341.ActivityPreferencesCubit(
        gh<_i227.GetActivityPreferencesUseCase>(),
        gh<_i227.SaveActivityPreferencesUseCase>(),
      ),
    );
    gh.lazySingleton<_i139.GetNotificationsUseCase>(
      () => _i139.GetNotificationsUseCase(gh<_i54.NotificationsRepository>()),
    );
    gh.lazySingleton<_i752.HasUnseenNotificationsUseCase>(
      () => _i752.HasUnseenNotificationsUseCase(
        gh<_i54.NotificationsRepository>(),
      ),
    );
    gh.lazySingleton<_i603.MarkNotificationsSeenUseCase>(
      () => _i603.MarkNotificationsSeenUseCase(
        gh<_i54.NotificationsRepository>(),
      ),
    );
    gh.factory<_i9.HomeCubit>(
      () => _i9.HomeCubit(
        gh<_i261.GetHomeUseCase>(),
        gh<_i351.GetLocationsUseCase>(),
      ),
    );
    gh.factory<_i131.CalendarCubit>(
      () => _i131.CalendarCubit(gh<_i631.GetReservationsUseCase>()),
    );
    gh.factory<_i405.NotificationsCubit>(
      () => _i405.NotificationsCubit(
        gh<_i838.GetNotificationsUseCase>(),
        gh<_i838.MarkNotificationsSeenUseCase>(),
      ),
    );
    gh.factoryParam<
      _i396.ReservationDetailsCubit,
      _i982.ReservationEntity,
      dynamic
    >(
      (reservation, _) => _i396.ReservationDetailsCubit(
        gh<_i631.GetReservationDetailsUseCase>(),
        gh<_i631.WithdrawReservationUseCase>(),
        reservation,
      ),
    );
    gh.factory<_i405.NotificationsBadgeCubit>(
      () => _i405.NotificationsBadgeCubit(
        gh<_i838.HasUnseenNotificationsUseCase>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}
