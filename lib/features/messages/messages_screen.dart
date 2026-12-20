import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/helper_avatar.dart';
import '../../core/widgets/search_field.dart';

class _Conversation {
  const _Conversation({
    required this.name,
    required this.role,
    required this.lastMessage,
    required this.time,
    this.avatar,
    this.unread = 0,
    this.online = false,
  });

  final String name;
  final String role;
  final String lastMessage;
  final String time;
  final String? avatar;
  final int unread;
  final bool online;
}

// TODO: بدّلي الداتا دي بالمحادثات الحقيقية من الباك إند
const _conversations = <_Conversation>[
  _Conversation(
    name: 'طارق منصور',
    role: 'السباكة',
    lastMessage: 'وضحت الصورة، معايا القطعة المطلوبة وهوصلك في الميعاد.',
    time: '10:19 ص',
    avatar: 'assets/images/profiles/tarek.jpg',
    unread: 2,
    online: true,
  ),
  _Conversation(
    name: 'زيد المطيري',
    role: 'الكهرباء',
    lastMessage: 'تمام، هراجع القواطع وأبلغك بالنتيجة.',
    time: 'أمس',
    avatar: 'assets/images/profiles/zaid.jpg',
  ),
  _Conversation(
    name: 'عمر فاروق',
    role: 'النجارة',
    lastMessage: 'ممكن تبعتيلي مقاسات الدولاب؟',
    time: 'الأحد',
    avatar: 'assets/images/profiles/omar.jpg',
    online: true,
  ),
];

/// تاب "الرسائل": قايمة المحادثات، والضغط على محادثة بيفتح /chat
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final visible = _conversations
        .where((c) => c.name.contains(_query) || c.role.contains(_query))
        .toList();

    return Column(
      children: [
        const AppTopBar(title: 'الرسائل', showBack: false),
        Expanded(
          child: ListView(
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
              if (visible.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Text('مفيش محادثات هنا', style: textTheme.bodySmall),
                  ),
                )
              else
                for (final c in visible)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _ConversationTile(conversation: c),
                  ),
            ],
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
          HelperAvatar(radius: 26, imageAsset: c.avatar, online: c.online),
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
                    if (c.unread > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text('${c.unread}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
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
