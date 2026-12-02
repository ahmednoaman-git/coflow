import '../enums/enums.dart';

/// Request for a facility's [type] listing (`services/{facilityId}?type=`).
class GetFacilityServicesDto {
  const GetFacilityServicesDto({required this.facilityId, required this.type});

  final int facilityId;
  final FacilityServiceType type;
}
