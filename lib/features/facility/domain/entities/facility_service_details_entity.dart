import 'package:freezed_annotation/freezed_annotation.dart';

import 'facility_service_level.dart';

part 'facility_service_details_entity.freezed.dart';

@freezed
abstract class FacilityServiceTicketEntity with _$FacilityServiceTicketEntity {
  const factory FacilityServiceTicketEntity({
    required int id,
    required String name,
    required double price,

    /// What the ticket sells for when it is reduced — by its own discount or
    /// an active discount promotion. Null when it sells at full price.
    double? discountPrice,

    required String currency,
  }) = _FacilityServiceTicketEntity;
}

@freezed
abstract class FacilityServiceLocationEntity with _$FacilityServiceLocationEntity {
  const factory FacilityServiceLocationEntity({
    required int id,
    required String name,
    String? link,
  }) = _FacilityServiceLocationEntity;
}

@freezed
abstract class FacilityServiceInstructorEntity with _$FacilityServiceInstructorEntity {
  const FacilityServiceInstructorEntity._();

  const factory FacilityServiceInstructorEntity({
    required int id,
    required String fullName,

    /// A Coflow instructor account, as opposed to a name the facility typed.
    required bool isRegistered,
  }) = _FacilityServiceInstructorEntity;
}

/// Full details for a single GO/PRO activity or flow.
@freezed
abstract class FacilityServiceDetailsEntity with _$FacilityServiceDetailsEntity {
  const factory FacilityServiceDetailsEntity({
    required int id,
    required String name,
    String? description,
    String? requirements,
    String? conditions,
    required List<String> imageUrls,
    String? durationLabel,
    FacilityServiceLevel? level,
    required List<FacilityServiceTicketEntity> tickets,
    required List<FacilityServiceLocationEntity> locations,
    required List<FacilityServiceInstructorEntity> instructors,
  }) = _FacilityServiceDetailsEntity;
}
