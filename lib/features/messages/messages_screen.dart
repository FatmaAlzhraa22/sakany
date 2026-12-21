import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/helper_avatar.dart';
import '../../core/widgets/search_field.dart';
import '../../data/app_repositories.dart';
import '../../data/models/request_model.dart';

/// محادثة مع فني، مبنية من آخر حجز بين المستخدم والفني.
///
/// ملاحظة: الرسائل نفسها لسه مش متخزنة في الباك إند (محتاجة
/// collection conversations/messages — مش ضمن المطلوب الحالي)،
/// فالقايمة بتعرض آخر طلب وحالته لحد ما الشات يتربط.
class _Conversation {
  const _Conversation({
    required this.name,
    required this.role,
    required this.lastMessage,
    required this.time,
    this.avatar,
  });

  final String name;
  final String role;
  final String lastMessage;
  final String time;
  final String? avatar;

  factory _Conversation.fromBooking(RequestModel booking) {
    final date = booking.updatedAt ?? booking.createdAt;
    return _Conversation(
      name: booking.technicianName,
      role: booking.categoryName.isEmpty ? 'خدمة' : booking.categoryName,
      lastMessage: booking.description.isEmpty
          ? '${booking.serviceType} • ${booking.status.label}'
          : '${booking.serviceType} • ${booking.status.label} — ${booking.description}',
      time: _timeLabel(date),
      avatar: booking.technicianPhotoUrl != null &&
              booking.technicianPhotoUrl!.startsWith('assets/')
          ? booking.technicianPhotoUrl
          : null,
    );
  }

  static String _timeLabel(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) {
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final period = date.hour < 12 ? 'ص' : 'م';
      final minute = date.minute.toString().padLeft(2, '0');
      return '$hour:$minute $period';
    }
    if (diff == 1) return 'أمس';
    if (diff < 7) return 'قبل $diff أيام';
    return '${date.day}/${date.month}';
  }
}

/// تاب "الرسائل": قايمة المحادثات، والضغط على محادثة بيفتح /chat
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  late final Stream<List<RequestModel>> _bookings = AppRepositories
      .instance.bookings
      .watchMyBookings(AppRepositories.instance.currentUser.id);

  String _query = '';

  /// محادثة واحدة لكل فني، بآخر حجز بينهم.
  List<_Conversation> _conversations(List<RequestModel> bookings) {
    final latest = <String, RequestModel>{};
    for (final booking in bookings) {
      final current = latest[booking.technicianId];
      final bookingDate = booking.updatedAt ?? booking.createdAt ?? DateTime(2000);
      final currentDate = current?.updatedAt ?? current?.createdAt ?? DateTime(2000);
      if (current == null || bookingDate.isAfter(currentDate)) {
        latest[booking.technicianId] = booking;
      }
    }
    final list = latest.values.map(_Conversation.fromBooking).toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        const AppTopBar(title: 'الرسائل', showBack: false),
        Expanded(
          child: StreamBuilder<List<RequestModel>>(
            stream: _bookings,
            builder: (context, snapshot) {
              final loading = !snapshot.hasData;
              final all = snapshot.hasData
                  ? _conversations(snapshot.data!)
                  : const <_Conversation>[];
              final visible = all
                  .where((c) => c.name.contains(_query) || c.role.contains(_query))
                  .toList();

              return ListView(
                // 100 تحت عشان الـ bottom nav العايم
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('المحادثات', style: textTheme.headlineMedium),
                      Text('${visible.length} محادثات', style: textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SearchField(
                    hint: 'ابحثي في المحادثات',
                    onChanged: (v) => setState(() => _query = v.trim()),
                  ),
                  const SizedBox(height: 16),
                  if (loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(color: AppColors.primary),
                      ),
                    )
                  else if (snapshot.hasError)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text('مقدرناش نحمّل المحادثات', style: textTheme.bodySmall),
                      ),
                    )
                  else if (visible.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          all.isEmpty
                              ? 'لسه مفيش محادثات. اطلب خدمة من أي فني وهتظهر هنا.'
                              : 'مفيش محادثات هنا',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall,
                        ),
                      ),
                    )
                  else
                    for (final c in visible)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _ConversationTile(conversation: c),
                      ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation});

  final _Conversation conversation;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final c = conversation;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => context.push('/chat'),
      child: Row(
        children: [
          HelperAvatar(radius: 26, imageAsset: c.avatar),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(c.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleMedium),
                    ),
                    Text(c.time, style: textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 2),
                Text(c.role,
                    style: textTheme.bodySmall
                        ?.copyWith(color: AppColors.primary)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(c.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
