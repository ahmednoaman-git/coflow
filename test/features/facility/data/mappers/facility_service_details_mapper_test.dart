import 'package:coflow_users_v2/features/facility/data/mappers/mappers.dart';
import 'package:coflow_users_v2/features/facility/data/models/models.dart';
import 'package:coflow_users_v2/features/facility/domain/enums/enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FacilityServiceDetailsMapper.toEntity', () {
    test('sorts images by sort order and maps their urls', () {
      final entity = FacilityServiceDetailsMapper.toEntity(
        const FacilityServiceDetailsModel(
          id: 1,
          name: 'Test Service',
          images: [
            FacilityServiceImageModel(id: 1, file: 'second.jpg', sort: 2, type: 'image'),
            FacilityServiceImageModel(id: 2, file: 'first.jpg', sort: 1, type: 'image'),
          ],
        ),
        FacilityServiceType.go,
      );

      expect(entity.imageUrls, ['first.jpg', 'second.jpg']);
    });

    test('falls back to the primary image when images is empty', () {
      final entity = FacilityServiceDetailsMapper.toEntity(
        const FacilityServiceDetailsModel(id: 1, name: 'Test Service', image: 'primary.jpg'),
        FacilityServiceType.go,
      );

      expect(entity.imageUrls, ['primary.jpg']);
    });

    test('returns an empty list when there is no primary image either', () {
      final entity = FacilityServiceDetailsMapper.toEntity(
        const FacilityServiceDetailsModel(id: 1, name: 'Test Service'),
        FacilityServiceType.go,
      );

      expect(entity.imageUrls, isEmpty);
    });

    test('drops the discount price when hasDiscount is false', () {
      final entity = FacilityServiceDetailsMapper.toEntity(
        const FacilityServiceDetailsModel(
          id: 1,
          name: 'Test Service',
          tickets: [
            FacilityServiceTicketModel(
              id: 5,
              name: 'Ticket',
              price: 500,
              hasDiscount: false,
              discountPrice: 400,
              currency: 'EGP',
            ),
          ],
        ),
        FacilityServiceType.go,
      );

      expect(entity.tickets.single.discountPrice, isNull);
      expect(entity.tickets.single.price, 500);
    });

    test('keeps the discount price when hasDiscount is true', () {
      final entity = FacilityServiceDetailsMapper.toEntity(
        const FacilityServiceDetailsModel(
          id: 1,
          name: 'Test Service',
          tickets: [
            FacilityServiceTicketModel(
              id: 5,
              name: 'Ticket',
              price: 500,
              hasDiscount: true,
              discountPrice: 400,
              currency: 'EGP',
            ),
          ],
        ),
        FacilityServiceType.go,
      );

      expect(entity.tickets.single.discountPrice, 400);
    });

    test('lists registered instructors first, then the typed-in ones', () {
      final entity = FacilityServiceDetailsMapper.toEntity(
        const FacilityServiceDetailsModel(
          id: 1,
          name: 'Test Service',
          instructors: [FacilityServiceInstructorModel(id: 110, fullName: 'Mazen Attia')],
          otherInstructors: [
            FacilityServiceInstructorModel(id: 795, firstName: 'Amr', lastName: 'Nabil'),
            FacilityServiceInstructorModel(id: 796, firstName: ' ', lastName: ''),
          ],
        ),
        FacilityServiceType.pro,
      );

      expect(entity.instructors.map((i) => (i.fullName, i.isRegistered)), [
        ('Mazen Attia', true),
        ('Amr Nabil', false),
      ]);
    });

    test('parses the live PRO payload, where instructors carry only full_name', () {
      final model = FacilityServiceDetailsModel.fromJson({
        'id': 590,
        'name': 'L2 - Climbing Course',
        'instructors': [
          {'id': 110, 'full_name': 'Mazen Attia', 'title': 'Animal Flow Coach'},
        ],
        'other_instructors': [
          {'id': 795, 'first_name': 'Mahmoud', 'last_name': 'Fouad', 'service_id': 590},
        ],
      });

      final entity = FacilityServiceDetailsMapper.toEntity(model, FacilityServiceType.pro);

      expect(entity.instructors.map((i) => i.fullName), ['Mazen Attia', 'Mahmoud Fouad']);
    });

    test('passes nullable text fields through unchanged', () {
      final entity = FacilityServiceDetailsMapper.toEntity(
        const FacilityServiceDetailsModel(id: 1, name: 'Test Service'),
        FacilityServiceType.go,
      );

      expect(entity.description, isNull);
      expect(entity.requirements, isNull);
      expect(entity.conditions, isNull);
    });
  });
}
