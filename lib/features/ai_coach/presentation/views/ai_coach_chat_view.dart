import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/liquid_glass.dart';
import '../../../../core/ui/page_kit.dart';
import '../../domain/services/ai_coach_service.dart';
import '../viewmodels/ai_coach_notifier.dart';
import '../../data/models/ai_message_model.dart';

class AiCoachChatView extends ConsumerStatefulWidget {
  const AiCoachChatView({super.key});

  @override
  ConsumerState<AiCoachChatView> createState() => _AiCoachChatViewState();
}

class _AiCoachChatViewState extends ConsumerState<AiCoachChatView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<String> _quickPrompts = const [
    '🧠 Analyze My Week',
    '🧘 CBT Urge Support',
    '📵 Digital Detox Tips',
    '📊 Status Report',
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutQuad,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    AppHaptics.mediumImpact();
    ref.read(aiCoachProvider.notifier).sendMessage(text);
    _messageController.clear();
    _scrollToBottom();
  }

  void _sendQuickPrompt(String promptText) {
    AppHaptics.mediumImpact();
    final cleanPrompt = promptText.replaceFirst(RegExp(r'^[\u2000-\u3000\u2700-\u27BF\uE000-\uF8FF\uD83C-\uDBFF\uDC00-\uDFFF\u2600-\u26FF] '), '');
    ref.read(aiCoachProvider.notifier).sendMessage(cleanPrompt);
    _scrollToBottom();
  }

  Future<void> _showApiKeyDialog() =>
      showDialog<void>(context: context, builder: (_) => const _CoachSettingsDialog());

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(aiCoachProvider);

    // Auto-scroll on initial load or new messages
    ref.listen<AiCoachState>(aiCoachProvider, (prev, next) {
      if (prev?.messages.length != next.messages.length || next.isSending) {
        _scrollToBottom();
      }
    });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LiquidBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Top AppBar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        AppHaptics.lightImpact();
                        Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.borderAccent),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppTheme.textPrimary,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Coach',
                            style: GoogleFonts.outfit(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            'Not a doctor. In danger, call your emergency number.',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Reset Chat & Configure Key
                    IconButton(
                      icon: Icon(Icons.tune_rounded, color: AppTheme.primary, size: 20),
                      onPressed: _showApiKeyDialog,
                      tooltip: 'Settings of the coach',
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_sweep_rounded, color: AppTheme.error, size: 20),
                      onPressed: () async {
                        if (await confirm(context,
                            title: 'Delete the chat?', text: 'This cannot be undone.', action: 'Delete', isDanger: true)) {
                          await ref.read(aiCoachProvider.notifier).clearHistory();
                        }
                      },
                      tooltip: 'Delete the chat',
                    ),
                  ],
                ),
              ),

              // Chat Messages list
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  itemCount: chatState.messages.length + (chatState.isSending ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == chatState.messages.length) {
                      return const _TypingIndicatorBubble();
                    }

                    final message = chatState.messages[index];
                    return _MessageBubble(message: message);
                  },
                ),
              ),

              if (chatState.problem != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text('${chatState.problem} This answer comes from your phone.',
                      style: TextStyle(color: AppTheme.warning, fontSize: 12)),
                ),

              // Quick Action Chips (Only shown when not busy generating response)
              if (!chatState.isSending)
                Container(
                  height: 48,
                  margin: const EdgeInsets.only(bottom: 6),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _quickPrompts.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return ChoiceChip(
                        label: Text(_quickPrompts[index]),
                        selected: false,
                        onSelected: (_) => _sendQuickPrompt(_quickPrompts[index]),
                        backgroundColor: AppTheme.surfaceRaised.withValues(alpha: 0.8),
                        labelStyle: GoogleFonts.inter(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                        side: BorderSide(color: AppTheme.primary.withValues(alpha: 0.28)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      );
                    },
                  ),
                ),

              // Input box panel
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: LiquidGlassPanel(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  radius: 20,
                  shadows: const [],
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _messageController,
                          textCapitalization: TextCapitalization.sentences,
                          style: TextStyle(color: AppTheme.textPrimary, fontSize: 14),
                          decoration: InputDecoration(
                            hintText: 'Write to the coach',
                            hintStyle: TextStyle(color: AppTheme.textHint.withValues(alpha: 0.65)),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                          ),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Send Button
                      GestureDetector(
                        onTap: chatState.isSending ? null : _sendMessage,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: chatState.isSending ? null : AppTheme.primaryGradient,
                            color: chatState.isSending ? AppTheme.border : null,
                            shape: BoxShape.circle,
                            boxShadow: chatState.isSending ? null : AppTheme.primaryGlow,
                          ),
                          child: Icon(
                            Icons.send_rounded,
                            color: chatState.isSending ? AppTheme.textSecondary : AppTheme.onPrimary,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final AiMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final alignment = isUser ? Alignment.centerRight : Alignment.centerLeft;
    final leadingPadding = isUser ? 50.0 : 0.0;
    final trailingPadding = isUser ? 0.0 : 50.0;

    return Container(
      alignment: alignment,
      padding: EdgeInsets.only(bottom: 12, left: leadingPadding, right: trailingPadding),
      child: LiquidGlassPanel(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        radius: 18,
        shadows: const [],
        tint: isUser ? AppTheme.primary.withValues(alpha: 0.12) : null,
        borderColor: isUser ? AppTheme.primary.withValues(alpha: 0.32) : AppTheme.border,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFormattedText(message.content),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isUser ? Icons.person_outline_rounded : Icons.security_rounded,
                  size: 11,
                  color: isUser ? AppTheme.primary : AppTheme.textHint,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatTime(message.timestamp),
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textHint,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Parses text to support bold **markdown** formats inside the app without extra package
  Widget _buildFormattedText(String content) {
    final List<TextSpan> spans = [];
    final pattern = RegExp(r'\*\*(.*?)\*\*');
    int start = 0;

    for (final match in pattern.allMatches(content)) {
      if (match.start > start) {
        spans.add(TextSpan(
          text: content.substring(start, match.start),
          style: GoogleFonts.inter(color: AppTheme.textPrimary, fontSize: 13, height: 1.45),
        ));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: GoogleFonts.inter(
          color: AppTheme.primary.withValues(alpha: 1.0) == AppTheme.primaryLight ? AppTheme.primary : AppTheme.textPrimary,
          fontWeight: FontWeight.w900,
          fontSize: 13,
          height: 1.45,
        ),
      ));
      start = match.end;
    }

    if (start < content.length) {
      spans.add(TextSpan(
        text: content.substring(start),
        style: GoogleFonts.inter(color: AppTheme.textPrimary, fontSize: 13, height: 1.45),
      ));
    }

    return RichText(
      text: TextSpan(children: spans),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m $period';
  }
}

class _TypingIndicatorBubble extends StatefulWidget {
  const _TypingIndicatorBubble();

  @override
  State<_TypingIndicatorBubble> createState() => _TypingIndicatorBubbleState();
}

class _TypingIndicatorBubbleState extends State<_TypingIndicatorBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(bottom: 12, right: 100),
      child: LiquidGlassPanel(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        radius: 18,
        shadows: const [],
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                final double delay = index * 0.2;
                final double animValue = ((_controller.value + delay) % 1.0);
                final double opacity = animValue < 0.5 ? 0.3 + animValue : 1.3 - animValue;

                return Opacity(
                  opacity: opacity.clamp(0.2, 1.0),
                  child: Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}

class _CoachSettingsDialog extends ConsumerStatefulWidget {
  const _CoachSettingsDialog();

  @override
  ConsumerState<_CoachSettingsDialog> createState() => _CoachSettingsDialogState();
}

class _CoachSettingsDialogState extends ConsumerState<_CoachSettingsDialog> {
  late final _prefs = ref.read(sharedPreferencesProvider);
  late final _key = TextEditingController(text: _prefs.getString(AiCoachNotifier.keyKey));
  late final _model =
      TextEditingController(text: _prefs.getString(AiCoachNotifier.modelKey) ?? AiCoachService.defaultModel);

  @override
  void dispose() {
    _key.dispose();
    _model.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final key = _key.text.trim(), model = _model.text.trim();
    key.isEmpty ? await _prefs.remove(AiCoachNotifier.keyKey) : await _prefs.setString(AiCoachNotifier.keyKey, key);
    RegExp(r'^[\w.-]+$').hasMatch(model)
        ? await _prefs.setString(AiCoachNotifier.modelKey, model)
        : await _prefs.remove(AiCoachNotifier.modelKey);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Settings of the coach'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Without a key the coach answers with fixed texts from your phone. With your own Gemini key, '
                'your messages are sent to Google.'),
            const SizedBox(height: 14),
            TextField(
              controller: _key,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(labelText: 'Gemini key'),
            ),
            const SizedBox(height: 10),
            TextField(controller: _model, autocorrect: false, decoration: const InputDecoration(labelText: 'Model')),
            SettingSwitch(
              icon: Icons.query_stats_rounded,
              title: 'Send my numbers of today, too',
              subtitle: 'Focus, sleep, water, mood, recovery streak and most common trigger',
              value: ref.watch(appSettingsProvider).shareStatsWithAi,
              onChanged: (on) => ref.read(appSettingsProvider.notifier).set('share_stats_with_ai', on),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: _save, child: const Text('Save')),
        ],
      );
}
