// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'facility_details_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FacilityDetailsState {

 CollapsedFacilityEntity get facility;/// False while [facility] is a preview whose account type, subscription
/// and payment type are still unknown — the screen was opened from a
/// payload without them, and they come with the profile. The tabs wait on
/// it.
 bool get isResolved; FacilityDetailsTab get selectedTab; FacilityPricingTab get selectedPricingTab;/// The side of the Activities tab's GO/PRO switch (PRO facilities).
 FacilityServiceType get selectedActivityType; AsyncState<FacilityProfileEntity> get profileRequest; AsyncState<List<FacilityPromotionEntity>> get promotionsRequest; AsyncState<List<FacilityTicketEntity>> get ticketsRequest; AsyncState<FacilityServicesEntity> get goRequest; AsyncState<FacilityServicesEntity> get flowsRequest; AsyncState<FacilityServicesEntity> get proRequest;/// Outcome of the save toggle's taps: idle while the user is tapping or
/// the server catches up, then the saved flag the server settled on, or
/// the failure that put the bookmark back. The flags themselves live on
/// the loaded profile, which the toggle updates in place.
 AsyncState<bool> get saveRequest;
/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FacilityDetailsStateCopyWith<FacilityDetailsState> get copyWith => _$FacilityDetailsStateCopyWithImpl<FacilityDetailsState>(this as FacilityDetailsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FacilityDetailsState&&(identical(other.facility, facility) || other.facility == facility)&&(identical(other.isResolved, isResolved) || other.isResolved == isResolved)&&(identical(other.selectedTab, selectedTab) || other.selectedTab == selectedTab)&&(identical(other.selectedPricingTab, selectedPricingTab) || other.selectedPricingTab == selectedPricingTab)&&(identical(other.selectedActivityType, selectedActivityType) || other.selectedActivityType == selectedActivityType)&&(identical(other.profileRequest, profileRequest) || other.profileRequest == profileRequest)&&(identical(other.promotionsRequest, promotionsRequest) || other.promotionsRequest == promotionsRequest)&&(identical(other.ticketsRequest, ticketsRequest) || other.ticketsRequest == ticketsRequest)&&(identical(other.goRequest, goRequest) || other.goRequest == goRequest)&&(identical(other.flowsRequest, flowsRequest) || other.flowsRequest == flowsRequest)&&(identical(other.proRequest, proRequest) || other.proRequest == proRequest)&&(identical(other.saveRequest, saveRequest) || other.saveRequest == saveRequest));
}


@override
int get hashCode => Object.hash(runtimeType,facility,isResolved,selectedTab,selectedPricingTab,selectedActivityType,profileRequest,promotionsRequest,ticketsRequest,goRequest,flowsRequest,proRequest,saveRequest);

@override
String toString() {
  return 'FacilityDetailsState(facility: $facility, isResolved: $isResolved, selectedTab: $selectedTab, selectedPricingTab: $selectedPricingTab, selectedActivityType: $selectedActivityType, profileRequest: $profileRequest, promotionsRequest: $promotionsRequest, ticketsRequest: $ticketsRequest, goRequest: $goRequest, flowsRequest: $flowsRequest, proRequest: $proRequest, saveRequest: $saveRequest)';
}


}

/// @nodoc
abstract mixin class $FacilityDetailsStateCopyWith<$Res>  {
  factory $FacilityDetailsStateCopyWith(FacilityDetailsState value, $Res Function(FacilityDetailsState) _then) = _$FacilityDetailsStateCopyWithImpl;
@useResult
$Res call({
 CollapsedFacilityEntity facility, bool isResolved, FacilityDetailsTab selectedTab, FacilityPricingTab selectedPricingTab, FacilityServiceType selectedActivityType, AsyncState<FacilityProfileEntity> profileRequest, AsyncState<List<FacilityPromotionEntity>> promotionsRequest, AsyncState<List<FacilityTicketEntity>> ticketsRequest, AsyncState<FacilityServicesEntity> goRequest, AsyncState<FacilityServicesEntity> flowsRequest, AsyncState<FacilityServicesEntity> proRequest, AsyncState<bool> saveRequest
});


$CollapsedFacilityEntityCopyWith<$Res> get facility;$AsyncStateCopyWith<FacilityProfileEntity, $Res> get profileRequest;$AsyncStateCopyWith<List<FacilityPromotionEntity>, $Res> get promotionsRequest;$AsyncStateCopyWith<List<FacilityTicketEntity>, $Res> get ticketsRequest;$AsyncStateCopyWith<FacilityServicesEntity, $Res> get goRequest;$AsyncStateCopyWith<FacilityServicesEntity, $Res> get flowsRequest;$AsyncStateCopyWith<FacilityServicesEntity, $Res> get proRequest;$AsyncStateCopyWith<bool, $Res> get saveRequest;

}
/// @nodoc
class _$FacilityDetailsStateCopyWithImpl<$Res>
    implements $FacilityDetailsStateCopyWith<$Res> {
  _$FacilityDetailsStateCopyWithImpl(this._self, this._then);

  final FacilityDetailsState _self;
  final $Res Function(FacilityDetailsState) _then;

/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? facility = null,Object? isResolved = null,Object? selectedTab = null,Object? selectedPricingTab = null,Object? selectedActivityType = null,Object? profileRequest = null,Object? promotionsRequest = null,Object? ticketsRequest = null,Object? goRequest = null,Object? flowsRequest = null,Object? proRequest = null,Object? saveRequest = null,}) {
  return _then(_self.copyWith(
facility: null == facility ? _self.facility : facility // ignore: cast_nullable_to_non_nullable
as CollapsedFacilityEntity,isResolved: null == isResolved ? _self.isResolved : isResolved // ignore: cast_nullable_to_non_nullable
as bool,selectedTab: null == selectedTab ? _self.selectedTab : selectedTab // ignore: cast_nullable_to_non_nullable
as FacilityDetailsTab,selectedPricingTab: null == selectedPricingTab ? _self.selectedPricingTab : selectedPricingTab // ignore: cast_nullable_to_non_nullable
as FacilityPricingTab,selectedActivityType: null == selectedActivityType ? _self.selectedActivityType : selectedActivityType // ignore: cast_nullable_to_non_nullable
as FacilityServiceType,profileRequest: null == profileRequest ? _self.profileRequest : profileRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<FacilityProfileEntity>,promotionsRequest: null == promotionsRequest ? _self.promotionsRequest : promotionsRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<List<FacilityPromotionEntity>>,ticketsRequest: null == ticketsRequest ? _self.ticketsRequest : ticketsRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<List<FacilityTicketEntity>>,goRequest: null == goRequest ? _self.goRequest : goRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<FacilityServicesEntity>,flowsRequest: null == flowsRequest ? _self.flowsRequest : flowsRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<FacilityServicesEntity>,proRequest: null == proRequest ? _self.proRequest : proRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<FacilityServicesEntity>,saveRequest: null == saveRequest ? _self.saveRequest : saveRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<bool>,
  ));
}
/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CollapsedFacilityEntityCopyWith<$Res> get facility {
  
  return $CollapsedFacilityEntityCopyWith<$Res>(_self.facility, (value) {
    return _then(_self.copyWith(facility: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<FacilityProfileEntity, $Res> get profileRequest {
  
  return $AsyncStateCopyWith<FacilityProfileEntity, $Res>(_self.profileRequest, (value) {
    return _then(_self.copyWith(profileRequest: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<List<FacilityPromotionEntity>, $Res> get promotionsRequest {
  
  return $AsyncStateCopyWith<List<FacilityPromotionEntity>, $Res>(_self.promotionsRequest, (value) {
    return _then(_self.copyWith(promotionsRequest: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<List<FacilityTicketEntity>, $Res> get ticketsRequest {
  
  return $AsyncStateCopyWith<List<FacilityTicketEntity>, $Res>(_self.ticketsRequest, (value) {
    return _then(_self.copyWith(ticketsRequest: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<FacilityServicesEntity, $Res> get goRequest {
  
  return $AsyncStateCopyWith<FacilityServicesEntity, $Res>(_self.goRequest, (value) {
    return _then(_self.copyWith(goRequest: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<FacilityServicesEntity, $Res> get flowsRequest {
  
  return $AsyncStateCopyWith<FacilityServicesEntity, $Res>(_self.flowsRequest, (value) {
    return _then(_self.copyWith(flowsRequest: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<FacilityServicesEntity, $Res> get proRequest {
  
  return $AsyncStateCopyWith<FacilityServicesEntity, $Res>(_self.proRequest, (value) {
    return _then(_self.copyWith(proRequest: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<bool, $Res> get saveRequest {
  
  return $AsyncStateCopyWith<bool, $Res>(_self.saveRequest, (value) {
    return _then(_self.copyWith(saveRequest: value));
  });
}
}


/// Adds pattern-matching-related methods to [FacilityDetailsState].
extension FacilityDetailsStatePatterns on FacilityDetailsState {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FacilityDetailsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FacilityDetailsState() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FacilityDetailsState value)  $default,){
final _that = this;
switch (_that) {
case _FacilityDetailsState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FacilityDetailsState value)?  $default,){
final _that = this;
switch (_that) {
case _FacilityDetailsState() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CollapsedFacilityEntity facility,  bool isResolved,  FacilityDetailsTab selectedTab,  FacilityPricingTab selectedPricingTab,  FacilityServiceType selectedActivityType,  AsyncState<FacilityProfileEntity> profileRequest,  AsyncState<List<FacilityPromotionEntity>> promotionsRequest,  AsyncState<List<FacilityTicketEntity>> ticketsRequest,  AsyncState<FacilityServicesEntity> goRequest,  AsyncState<FacilityServicesEntity> flowsRequest,  AsyncState<FacilityServicesEntity> proRequest,  AsyncState<bool> saveRequest)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FacilityDetailsState() when $default != null:
return $default(_that.facility,_that.isResolved,_that.selectedTab,_that.selectedPricingTab,_that.selectedActivityType,_that.profileRequest,_that.promotionsRequest,_that.ticketsRequest,_that.goRequest,_that.flowsRequest,_that.proRequest,_that.saveRequest);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CollapsedFacilityEntity facility,  bool isResolved,  FacilityDetailsTab selectedTab,  FacilityPricingTab selectedPricingTab,  FacilityServiceType selectedActivityType,  AsyncState<FacilityProfileEntity> profileRequest,  AsyncState<List<FacilityPromotionEntity>> promotionsRequest,  AsyncState<List<FacilityTicketEntity>> ticketsRequest,  AsyncState<FacilityServicesEntity> goRequest,  AsyncState<FacilityServicesEntity> flowsRequest,  AsyncState<FacilityServicesEntity> proRequest,  AsyncState<bool> saveRequest)  $default,) {final _that = this;
switch (_that) {
case _FacilityDetailsState():
return $default(_that.facility,_that.isResolved,_that.selectedTab,_that.selectedPricingTab,_that.selectedActivityType,_that.profileRequest,_that.promotionsRequest,_that.ticketsRequest,_that.goRequest,_that.flowsRequest,_that.proRequest,_that.saveRequest);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CollapsedFacilityEntity facility,  bool isResolved,  FacilityDetailsTab selectedTab,  FacilityPricingTab selectedPricingTab,  FacilityServiceType selectedActivityType,  AsyncState<FacilityProfileEntity> profileRequest,  AsyncState<List<FacilityPromotionEntity>> promotionsRequest,  AsyncState<List<FacilityTicketEntity>> ticketsRequest,  AsyncState<FacilityServicesEntity> goRequest,  AsyncState<FacilityServicesEntity> flowsRequest,  AsyncState<FacilityServicesEntity> proRequest,  AsyncState<bool> saveRequest)?  $default,) {final _that = this;
switch (_that) {
case _FacilityDetailsState() when $default != null:
return $default(_that.facility,_that.isResolved,_that.selectedTab,_that.selectedPricingTab,_that.selectedActivityType,_that.profileRequest,_that.promotionsRequest,_that.ticketsRequest,_that.goRequest,_that.flowsRequest,_that.proRequest,_that.saveRequest);case _:
  return null;

}
}

}

/// @nodoc


class _FacilityDetailsState implements FacilityDetailsState {
  const _FacilityDetailsState({required this.facility, this.isResolved = true, this.selectedTab = FacilityDetailsTab.profile, this.selectedPricingTab = FacilityPricingTab.tickets, this.selectedActivityType = FacilityServiceType.go, this.profileRequest = const AsyncState.idle(), this.promotionsRequest = const AsyncState.idle(), this.ticketsRequest = const AsyncState.idle(), this.goRequest = const AsyncState.idle(), this.flowsRequest = const AsyncState.idle(), this.proRequest = const AsyncState.idle(), this.saveRequest = const AsyncState.idle()});
  

@override final  CollapsedFacilityEntity facility;
/// False while [facility] is a preview whose account type, subscription
/// and payment type are still unknown — the screen was opened from a
/// payload without them, and they come with the profile. The tabs wait on
/// it.
@override@JsonKey() final  bool isResolved;
@override@JsonKey() final  FacilityDetailsTab selectedTab;
@override@JsonKey() final  FacilityPricingTab selectedPricingTab;
/// The side of the Activities tab's GO/PRO switch (PRO facilities).
@override@JsonKey() final  FacilityServiceType selectedActivityType;
@override@JsonKey() final  AsyncState<FacilityProfileEntity> profileRequest;
@override@JsonKey() final  AsyncState<List<FacilityPromotionEntity>> promotionsRequest;
@override@JsonKey() final  AsyncState<List<FacilityTicketEntity>> ticketsRequest;
@override@JsonKey() final  AsyncState<FacilityServicesEntity> goRequest;
@override@JsonKey() final  AsyncState<FacilityServicesEntity> flowsRequest;
@override@JsonKey() final  AsyncState<FacilityServicesEntity> proRequest;
/// Outcome of the save toggle's taps: idle while the user is tapping or
/// the server catches up, then the saved flag the server settled on, or
/// the failure that put the bookmark back. The flags themselves live on
/// the loaded profile, which the toggle updates in place.
@override@JsonKey() final  AsyncState<bool> saveRequest;

/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FacilityDetailsStateCopyWith<_FacilityDetailsState> get copyWith => __$FacilityDetailsStateCopyWithImpl<_FacilityDetailsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FacilityDetailsState&&(identical(other.facility, facility) || other.facility == facility)&&(identical(other.isResolved, isResolved) || other.isResolved == isResolved)&&(identical(other.selectedTab, selectedTab) || other.selectedTab == selectedTab)&&(identical(other.selectedPricingTab, selectedPricingTab) || other.selectedPricingTab == selectedPricingTab)&&(identical(other.selectedActivityType, selectedActivityType) || other.selectedActivityType == selectedActivityType)&&(identical(other.profileRequest, profileRequest) || other.profileRequest == profileRequest)&&(identical(other.promotionsRequest, promotionsRequest) || other.promotionsRequest == promotionsRequest)&&(identical(other.ticketsRequest, ticketsRequest) || other.ticketsRequest == ticketsRequest)&&(identical(other.goRequest, goRequest) || other.goRequest == goRequest)&&(identical(other.flowsRequest, flowsRequest) || other.flowsRequest == flowsRequest)&&(identical(other.proRequest, proRequest) || other.proRequest == proRequest)&&(identical(other.saveRequest, saveRequest) || other.saveRequest == saveRequest));
}


@override
int get hashCode => Object.hash(runtimeType,facility,isResolved,selectedTab,selectedPricingTab,selectedActivityType,profileRequest,promotionsRequest,ticketsRequest,goRequest,flowsRequest,proRequest,saveRequest);

@override
String toString() {
  return 'FacilityDetailsState(facility: $facility, isResolved: $isResolved, selectedTab: $selectedTab, selectedPricingTab: $selectedPricingTab, selectedActivityType: $selectedActivityType, profileRequest: $profileRequest, promotionsRequest: $promotionsRequest, ticketsRequest: $ticketsRequest, goRequest: $goRequest, flowsRequest: $flowsRequest, proRequest: $proRequest, saveRequest: $saveRequest)';
}


}

/// @nodoc
abstract mixin class _$FacilityDetailsStateCopyWith<$Res> implements $FacilityDetailsStateCopyWith<$Res> {
  factory _$FacilityDetailsStateCopyWith(_FacilityDetailsState value, $Res Function(_FacilityDetailsState) _then) = __$FacilityDetailsStateCopyWithImpl;
@override @useResult
$Res call({
 CollapsedFacilityEntity facility, bool isResolved, FacilityDetailsTab selectedTab, FacilityPricingTab selectedPricingTab, FacilityServiceType selectedActivityType, AsyncState<FacilityProfileEntity> profileRequest, AsyncState<List<FacilityPromotionEntity>> promotionsRequest, AsyncState<List<FacilityTicketEntity>> ticketsRequest, AsyncState<FacilityServicesEntity> goRequest, AsyncState<FacilityServicesEntity> flowsRequest, AsyncState<FacilityServicesEntity> proRequest, AsyncState<bool> saveRequest
});


@override $CollapsedFacilityEntityCopyWith<$Res> get facility;@override $AsyncStateCopyWith<FacilityProfileEntity, $Res> get profileRequest;@override $AsyncStateCopyWith<List<FacilityPromotionEntity>, $Res> get promotionsRequest;@override $AsyncStateCopyWith<List<FacilityTicketEntity>, $Res> get ticketsRequest;@override $AsyncStateCopyWith<FacilityServicesEntity, $Res> get goRequest;@override $AsyncStateCopyWith<FacilityServicesEntity, $Res> get flowsRequest;@override $AsyncStateCopyWith<FacilityServicesEntity, $Res> get proRequest;@override $AsyncStateCopyWith<bool, $Res> get saveRequest;

}
/// @nodoc
class __$FacilityDetailsStateCopyWithImpl<$Res>
    implements _$FacilityDetailsStateCopyWith<$Res> {
  __$FacilityDetailsStateCopyWithImpl(this._self, this._then);

  final _FacilityDetailsState _self;
  final $Res Function(_FacilityDetailsState) _then;

/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? facility = null,Object? isResolved = null,Object? selectedTab = null,Object? selectedPricingTab = null,Object? selectedActivityType = null,Object? profileRequest = null,Object? promotionsRequest = null,Object? ticketsRequest = null,Object? goRequest = null,Object? flowsRequest = null,Object? proRequest = null,Object? saveRequest = null,}) {
  return _then(_FacilityDetailsState(
facility: null == facility ? _self.facility : facility // ignore: cast_nullable_to_non_nullable
as CollapsedFacilityEntity,isResolved: null == isResolved ? _self.isResolved : isResolved // ignore: cast_nullable_to_non_nullable
as bool,selectedTab: null == selectedTab ? _self.selectedTab : selectedTab // ignore: cast_nullable_to_non_nullable
as FacilityDetailsTab,selectedPricingTab: null == selectedPricingTab ? _self.selectedPricingTab : selectedPricingTab // ignore: cast_nullable_to_non_nullable
as FacilityPricingTab,selectedActivityType: null == selectedActivityType ? _self.selectedActivityType : selectedActivityType // ignore: cast_nullable_to_non_nullable
as FacilityServiceType,profileRequest: null == profileRequest ? _self.profileRequest : profileRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<FacilityProfileEntity>,promotionsRequest: null == promotionsRequest ? _self.promotionsRequest : promotionsRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<List<FacilityPromotionEntity>>,ticketsRequest: null == ticketsRequest ? _self.ticketsRequest : ticketsRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<List<FacilityTicketEntity>>,goRequest: null == goRequest ? _self.goRequest : goRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<FacilityServicesEntity>,flowsRequest: null == flowsRequest ? _self.flowsRequest : flowsRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<FacilityServicesEntity>,proRequest: null == proRequest ? _self.proRequest : proRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<FacilityServicesEntity>,saveRequest: null == saveRequest ? _self.saveRequest : saveRequest // ignore: cast_nullable_to_non_nullable
as AsyncState<bool>,
  ));
}

/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CollapsedFacilityEntityCopyWith<$Res> get facility {
  
  return $CollapsedFacilityEntityCopyWith<$Res>(_self.facility, (value) {
    return _then(_self.copyWith(facility: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<FacilityProfileEntity, $Res> get profileRequest {
  
  return $AsyncStateCopyWith<FacilityProfileEntity, $Res>(_self.profileRequest, (value) {
    return _then(_self.copyWith(profileRequest: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<List<FacilityPromotionEntity>, $Res> get promotionsRequest {
  
  return $AsyncStateCopyWith<List<FacilityPromotionEntity>, $Res>(_self.promotionsRequest, (value) {
    return _then(_self.copyWith(promotionsRequest: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<List<FacilityTicketEntity>, $Res> get ticketsRequest {
  
  return $AsyncStateCopyWith<List<FacilityTicketEntity>, $Res>(_self.ticketsRequest, (value) {
    return _then(_self.copyWith(ticketsRequest: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<FacilityServicesEntity, $Res> get goRequest {
  
  return $AsyncStateCopyWith<FacilityServicesEntity, $Res>(_self.goRequest, (value) {
    return _then(_self.copyWith(goRequest: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<FacilityServicesEntity, $Res> get flowsRequest {
  
  return $AsyncStateCopyWith<FacilityServicesEntity, $Res>(_self.flowsRequest, (value) {
    return _then(_self.copyWith(flowsRequest: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<FacilityServicesEntity, $Res> get proRequest {
  
  return $AsyncStateCopyWith<FacilityServicesEntity, $Res>(_self.proRequest, (value) {
    return _then(_self.copyWith(proRequest: value));
  });
}/// Create a copy of FacilityDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AsyncStateCopyWith<bool, $Res> get saveRequest {
  
  return $AsyncStateCopyWith<bool, $Res>(_self.saveRequest, (value) {
    return _then(_self.copyWith(saveRequest: value));
  });
}
}

// dart format on
