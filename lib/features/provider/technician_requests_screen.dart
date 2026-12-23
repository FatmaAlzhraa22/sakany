import 'package:flutter/material.dart';

import '../../data/app_repositories.dart';
import '../../data/models/request_model.dart';
import '../../data/models/technician.dart';
import '../../shared/help_common.dart';
import 'create_profile_screen.dart';

/// الطلبات الجاية للفني: بيلاقي بروفايله هو الأول (ownerId = uid)،
/// وبعدها بيتابع حجوزاته في bookings ويتحرك بيها خطوة خطوة.
///
/// قواعد Firestore بتسمح للفني يغيّر الحالة لـ accepted / onTheWay / completed
/// بس، فمفيش زرار رفض هنا. الرفض أو الإلغاء من حق صاحب الطلب نفسه.
class TechnicianRequestsScreen extends StatefulWidget {
  const TechnicianRequestsScreen({super.key, this.technician});

  /// لو الشاشة اتفتحت من بروفايل الفني نفسه، بناخد البروفايل جاهز.
  final Technician? technician;

  @override
  State<TechnicianRequestsScreen> createState() =>
      _TechnicianRequestsScreenState();
}

class _TechnicianRequestsScreenState extends State<TechnicianRequestsScreen> {
  late Future<Technician?> _profile;

  @override
  void initState() {
    super.initState();
    _profile = _loadProfile();
  }

  Future<Technician?> _loadProfile() async {
    final ready = widget.technician;
    if (ready != null) return ready;

    final repositories = AppRepositories.instance;
    final user = repositories.currentUser;
    final technicianId = user.technicianId;

    if (technicianId != null && technicianId.isNotEmpty) {
      final technician = await repositories.technicians.getTechnician(technicianId);
      if (technician != null) return technician;
    }

    return repositories.technicians.getTechnicianByOwner(user.id);
  }

  Future<void> _moveTo(RequestModel request, BookingStatus status) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await AppRepositories.instance.bookings
          .updateStatus(request.id, status);
      messenger.showSnackBar(
        SnackBar(
          content: Text('الطلب بقى: ${status.label}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('مقدرناش نحدّث الطلب: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'الطلبات الجاية',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<Technician?>(
        future: _profile,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: kGreen),
            );
          }
          if (snapshot.hasError) {
            return _message(
              'مقدرناش نفتح طلباتك',
              'حصلت مشكلة في تحميل بروفايلك. جرّب تاني.',
            );
          }
          final technician = snapshot.data;
          if (technician == null) {
            return _message(
              'مفيش بروفايل فني على حسابك',
              'اعمل بروفايلك كفني الأول، وبعدها الطلبات هتوصل هنا.',
              action: TextButton.icon(
                onPressed: () async {
                  final created = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CreateProfileScreen(),
                    ),
                  );
                  if (created == true && mounted) {
                    setState(() => _profile = _loadProfile());
                  }
                },
                icon: const Icon(Icons.person_add_alt_1_rounded, color: kGreen),
                label: const Text(
                  'أنشئ بروفايلي',
                  style: TextStyle(color: kGreen, fontWeight: FontWeight.bold),
                ),
              ),
            );
          }
          return _requests(technician);
        },
      ),
    );
  }

  Widget _requests(Technician technician) {
    final bookings = AppRepositories.instance.bookings;

    return StreamBuilder<List<RequestModel>>(
      stream: bookings.watchTechnicianBookings(technician.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _message('مقدرناش نحمّل الطلبات', 'جرّب تفتح الشاشة تاني.');
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator(color: kGreen));
        }

        final requests = snapshot.data!;
        if (requests.isEmpty) {
          return _message(
            'مفيش طلبات لسه',
            'أول ما حد يحجز معاك هتلاقي الطلب هنا.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          itemCount: requests.length,
          itemBuilder: (context, index) => _card(requests[index]),
        );
      },
    );
  }

  Widget _card(RequestModel request) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.userName.isEmpty ? 'عميل سكني' : request.userName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: kTint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  request.status.label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: kGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            [request.serviceType, request.categoryName]
                .where((part) => part.isNotEmpty)
                .join(' • '),
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
          if (request.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(request.description, style: const TextStyle(height: 1.6)),
          ],
          const SizedBox(height: 10),
          _row(Icons.place_outlined, request.address),
          _row(Icons.schedule_outlined, request.timeSlot),
          _row(Icons.payments_outlined, '${request.estimatedPrice.toStringAsFixed(0)} جنيه'),
          const SizedBox(height: 12),
          _actions(request),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: kGreen),
          const SizedBox(width: 6),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _actions(RequestModel request) {
    final (label, next) = switch (request.status) {
      BookingStatus.pending => ('قبول الطلب', BookingStatus.accepted),
      BookingStatus.accepted => ('بدأت الطريق', BookingStatus.onTheWay),
      BookingStatus.onTheWay => ('تم إنجاز الخدمة', BookingStatus.completed),
      _ => ('', null),
    };

    if (next == null) return const SizedBox.shrink();

    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton(
        onPressed: () => _moveTo(request, next),
        style: ElevatedButton.styleFrom(
          backgroundColor: kGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _message(String title, String body, {Widget? action}) => Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.assignment_outlined, color: Colors.black38, size: 40),
              const SizedBox(height: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                body,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              if (action != null) ...[
                const SizedBox(height: 8),
                action,
              ],
            ],
          ),
        ),
      );
}
