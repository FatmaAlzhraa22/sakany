import 'package:flutter_test/flutter_test.dart';
import 'package:sakany/data/mock/mock_data.dart';
import 'package:sakany/data/mock/mock_repositories.dart';
import 'package:sakany/data/models/request_model.dart';
import 'package:sakany/data/models/delivery_request.dart';
import 'package:sakany/data/models/technician.dart';

void main() {
  group('Technician', () {
    test('fromMap/toFirestore بيفضلوا متسقين', () {
      final technician = MockData.technicians.first;
      final restored = Technician.fromMap(technician.toFirestore(), id: technician.id);

      expect(restored.id, technician.id);
      expect(restored.ownerId, technician.ownerId);
      expect(restored.name, technician.name);
      expect(restored.skills, technician.skills);
      expect(restored.categoryIds, technician.categoryIds);
      expect(restored.hourlyRate, technician.hourlyRate);
      expect(restored.workingHours, technician.workingHours);
      expect(restored.isAvailableToday, technician.isAvailableToday);
    });

    test('copyWith بيعدّل الحقول المطلوبة بس', () {
      final technician = MockData.technicians.first;
      final updated = technician.copyWith(bio: 'نبذة جديدة', hourlyRate: 50);

      expect(updated.bio, 'نبذة جديدة');
      expect(updated.hourlyRate, 50);
      expect(updated.name, technician.name);
      expect(updated.ownerId, technician.ownerId);
    });
  });

  group('MockTechnicianRepository', () {
    test('بيرجّع فنيين التصنيف بس مرتبين بالتقييم', () async {
      final repository = MockTechnicianRepository();
      final plumbers = await repository.getTechnicians(categoryId: 'plumbing');

      expect(plumbers, isNotEmpty);
      expect(plumbers.every((t) => t.categoryIds.contains('plumbing')), isTrue);
      for (var i = 1; i < plumbers.length; i++) {
        expect(plumbers[i - 1].rating >= plumbers[i].rating, isTrue);
      }
    });

    test('updateProfile بيحفظ وبيبلّغ الـstream', () async {
      final repository = MockTechnicianRepository();
      final technician = (await repository.getTechnician('tech_tarek'))!;
      final stream = repository.watchTechnician('tech_tarek');

      final first = await stream.first;
      expect(first?.bio, technician.bio);

      await repository.updateProfile(technician.copyWith(bio: 'شغل نظيف'));
      final after = await repository.watchTechnician('tech_tarek').first;
      expect(after?.bio, 'شغل نظيف');
    });

    test('تقييمات الفني بتترتب من الأحدث', () async {
      final repository = MockTechnicianRepository();
      final reviews = await repository.watchReviews('tech_tarek').first;

      expect(reviews, isNotEmpty);
      for (var i = 1; i < reviews.length; i++) {
        final previous = reviews[i - 1].createdAt ?? DateTime(2000);
        final current = reviews[i].createdAt ?? DateTime(2000);
        expect(previous.isAfter(current) || previous.isAtSameMomentAs(current), isTrue);
      }
    });
  });

  group('MockBookingRepository', () {
    test('الحجز الجديد بيظهر في حجوزات المستخدم بحالة pending', () async {
      final repository = MockBookingRepository();
      final before = await repository.watchMyBookings('user_demo').first;

      await repository.createBooking(
        RequestModel(
          id: '',
          userId: 'user_demo',
          userName: 'طارق منصور',
          technicianId: 'tech_zaid',
          technicianName: 'زيد المطيري',
          categoryId: 'electricity',
          categoryName: 'الكهرباء',
          serviceType: 'فحص القواطع',
          estimatedPrice: 45,
        ),
      );

      final after = await repository.watchMyBookings('user_demo').first;
      expect(after.length, before.length + 1);
      expect(after.first.status, BookingStatus.pending);
      expect(after.first.technicianId, 'tech_zaid');
    });

    test('إلغاء الحجز بيغيّر الحالة', () async {
      final repository = MockBookingRepository();
      await repository.cancelBooking('bk_1001');

      final bookings = await repository.watchMyBookings('user_demo').first;
      final cancelled = bookings.firstWhere((b) => b.id == 'bk_1001');
      expect(cancelled.status, BookingStatus.cancelled);
    });
  });

  group('MockDeliveryRepository', () {
    test('طلبات التوصيل بتاعة المستخدم بس', () async {
      final repository = MockDeliveryRepository();
      final deliveries = await repository.watchMyDeliveries('user_demo').first;

      expect(deliveries, isNotEmpty);
      expect(deliveries.every((d) => d.userId == 'user_demo'), isTrue);
    });

    test('إلغاء طلب توصيل', () async {
      final repository = MockDeliveryRepository();
      await repository.cancelDelivery('dl_2001');

      final delivery = await repository.getDelivery('dl_2001');
      expect(delivery?.status, DeliveryStatus.cancelled);
    });
  });
}
