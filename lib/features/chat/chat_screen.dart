import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/circle_icon_button.dart';
import '../../core/widgets/helper_avatar.dart';
import '../../core/widgets/status_pill.dart';

class _Message {
  const _Message({
    this.text,
    this.imageCaption,
    this.imageAsset,
    required this.mine,
    required this.time,
  });

  final String? text;

  /// لو مش null يبقى الرسالة صورة بالكابشن ده
  final String? imageCaption;

  /// مسار صورة الرسالة (من assets أو بعدين من الباك إند)
  final String? imageAsset;
  final bool mine;
  final String time;

  bool get isImage => imageCaption != null;
}

/// شاشة "المحادثة" مع المساعد
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();

  // TODO: بدّلي الرسائل دي بالداتا الحقيقية من الباك إند
  final _messages = <_Message>[
    const _Message(
      text: 'أهلاً يا سارة! أنا قريب من عنوانك، هوصل خلال 15 دقيقة.',
      mine: false,
      time: '10:14 ص',
    ),
    const _Message(
      text: 'تمام، بوابة العمارة رقم 14، الدور التاني شقة 28',
      mine: true,
      time: '10:15 ص',
    ),
    const _Message(
      text:
          'شكراً! ممكن تبعتلي صورة للمحبس اللي بيسرّب عشان أجهز القطع المناسبة معايا؟',
      mine: false,
      time: '10:16 ص',
    ),
    const _Message(
      imageCaption: 'المحبس أسفل الحوض',
      imageAsset: 'assets/images/sink_drain.jpg',
      mine: true,
      time: '10:18 ص',
    ),
    const _Message(
      text: 'وضحت الصورة، معايا القطعة المطلوبة وهوصلك في الميعاد.',
      mine: false,
      time: '10:19 ص',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _scrollToEnd();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _nowLabel() {
    final now = TimeOfDay.now();
    final hour = now.hourOfPeriod == 0 ? 12 : now.hourOfPeriod;
    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.period == DayPeriod.am ? 'ص' : 'م';
    return '$hour:$minute $period';
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    // TODO: ابعتي الرسالة للباك إند
    setState(() {
      _messages.add(_Message(text: text, mine: true, time: _nowLabel()));
    });
    _controller.clear();
    _scrollToEnd();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'المحادثة'),
      body: Column(
        children: [
          const _HelperHeader(),
          const _RequestStrip(),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              itemCount: _messages.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) return const _DayDivider('اليوم');
                return _Bubble(message: _messages[i - 1]);
              },
            ),
          ),
          _InputBar(controller: _controller, onSend: _send),
        ],
      ),
    );
  }
}

// ───────── هيدر المساعد (صورة + اسم + اتصال/معلومات) ─────────
class _HelperHeader extends StatelessWidget {
  const _HelperHeader();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      color: AppColors.cream,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        children: [
          const HelperAvatar(radius: 24, online: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('طارق منصور', style: textTheme.titleMedium),
                Text('متصل الآن • يرد خلال 5 دقايق',
                    style: textTheme.bodySmall),
              ],
            ),
          ),
          // TODO: اربطي الاتصال (url_launcher) وشاشة معلومات المساعد
          CircleIconButton(icon: Icons.phone_rounded, onTap: () {}),
          const SizedBox(width: 8),
          CircleIconButton(icon: Icons.info_outline_rounded, onTap: () {}),
        ],
      ),
    );
  }
}

// ───────── شريط الطلب الحالي ─────────
class _RequestStrip extends StatelessWidget {
  const _RequestStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.mint,
        border: Border(
          top: BorderSide(color: AppColors.border),
          bottom: BorderSide(color: AppColors.border),
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Text(
              'المساعدة الحالية: فحص تسريب • اليوم 2:00 م',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
            ),
          ),
          SizedBox(width: 8),
          StatusPill(
            label: 'تم التأكيد',
            icon: Icons.check_circle_outline_rounded,
            background: AppColors.cream,
            foreground: AppColors.success,
          ),
        ],
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  const _DayDivider(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Center(
        child: StatusPill(
          label: label,
          background: AppColors.cream,
          foreground: AppColors.textMuted,
        ),
      ),
    );
  }
}

// ───────── فقاعة الرسالة ─────────
class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final _Message message;

  @override
  Widget build(BuildContext context) {
    final mine = message.mine;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.75;
    final textColor = mine ? Colors.white : AppColors.textDark;

    const round = Radius.circular(18);
    const tail = Radius.circular(4);
    final radius = BorderRadiusDirectional.only(
      topStart: round,
      topEnd: round,
      bottomStart: mine ? round : tail,
      bottomEnd: mine ? tail : round,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        // start = اليمين في RTL (المساعد)، end = الشمال (أنا)
        crossAxisAlignment:
            mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Container(
              padding: message.isImage
                  ? const EdgeInsets.all(6)
                  : const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: mine ? AppColors.primary : AppColors.cream,
                borderRadius: radius,
                border: mine ? null : Border.all(color: AppColors.border),
              ),
              child: message.isImage
                  ? _buildImage(textColor)
                  : Text(
                      message.text ?? '',
                      style: TextStyle(
                          fontSize: 13.5, height: 1.5, color: textColor),
                    ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (mine) ...[
                const Icon(Icons.done_all_rounded,
                    size: 14, color: AppColors.sage),
                const SizedBox(width: 4),
              ],
              Text(message.time,
                  style: const TextStyle(
                      fontSize: 10.5, color: AppColors.textMuted)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImage(Color textColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: message.imageAsset != null
              ? Image.asset(
                  message.imageAsset!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                )
              : Container(
                  height: 150,
                  width: double.infinity,
                  alignment: Alignment.center,
                  color: AppColors.mint,
                  child: const Icon(Icons.image_outlined,
                      size: 40, color: AppColors.sage),
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
          child: Text(
            message.imageCaption ?? '',
            style: TextStyle(
                fontSize: 12.5, fontWeight: FontWeight.w700, color: textColor),
          ),
        ),
      ],
    );
  }
}

// ───────── شريط كتابة الرسالة ─────────
class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final pill = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      borderSide: const BorderSide(color: AppColors.border),
    );

    return Container(
      color: AppColors.cream,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // TODO: إرفاق صورة (image_picker)
            CircleIconButton(
                icon: Icons.add_photo_alternate_outlined, onTap: () {}),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'اكتب رسالتك...',
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: pill,
                  enabledBorder: pill,
                  focusedBorder: pill.copyWith(
                    borderSide: const BorderSide(
                        color: AppColors.primary, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // TODO: تسجيل رسالة صوتية
            CircleIconButton(icon: Icons.mic_none_rounded, onTap: () {}),
            const SizedBox(width: 8),
            CircleIconButton(
              icon: Icons.send_rounded,
              background: AppColors.primary,
              foreground: Colors.white,
              onTap: onSend,
            ),
          ],
        ),
      ),
    );
  }
}
