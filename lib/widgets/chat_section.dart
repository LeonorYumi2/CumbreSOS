import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/session.dart';
import 'expedition_panel.dart';

/// Chat cronológico refinado compartido entre andinista y rescatista.
///
/// Separa visualmente mensajes propios, recibidos y avisos discretos del sistema,
/// manteniendo comportamiento limpio del teclado y espacio para la navegación flotante.
class ChatSection extends StatefulWidget {
  const ChatSection({
    super.key,
    required this.currentRole,
    required this.messages,
    required this.onSend,
    this.isSending = false,
    this.errorMessage,
    this.bottomReservedHeight = 0,
  });

  final Role currentRole;
  final List<ChatMessage> messages;
  final Future<void> Function(String body) onSend;
  final bool isSending;
  final String? errorMessage;

  /// Espacio reservado inferior cuando hay barra de navegación flotante visible.
  final double bottomReservedHeight;

  @override
  State<ChatSection> createState() => _ChatSectionState();
}

class _ChatSectionState extends State<ChatSection> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _sendingLocal = false;

  @override
  void didUpdateWidget(covariant ChatSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.messages.length != oldWidget.messages.length) {
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _handleSubmit() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _sendingLocal || widget.isSending) return;
    setState(() => _sendingLocal = true);
    try {
      await widget.onSend(text);
      if (mounted) {
        _inputController.clear();
        _scrollToBottom();
      }
    } finally {
      if (mounted) {
        setState(() => _sendingLocal = false);
      }
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final busy = _sendingLocal || widget.isSending;

    return Column(
      children: [
        if (widget.errorMessage != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: StateNoticeBanner(
              message: widget.errorMessage!,
              severity: NoticeSeverity.error,
            ),
          ),
        Expanded(
          child: widget.messages.isEmpty
              ? _EmptyChatState(role: widget.currentRole)
              : ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  itemCount: widget.messages.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final msg = widget.messages[index];
                    final prevSender = index > 0
                        ? widget.messages[index - 1].sender
                        : null;
                    return _MessageTile(
                      message: msg,
                      currentRole: widget.currentRole,
                      showSenderHeader: prevSender != msg.sender,
                    );
                  },
                ),
        ),
        Container(
          color: AppColors.ivory,
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            10 + widget.bottomReservedHeight,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _inputController,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _handleSubmit(),
                  style: Theme.of(context).textTheme.bodyMedium,
                  decoration: const InputDecoration(
                    hintText: 'Escribe un mensaje...',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 48,
                width: 48,
                child: FilledButton(
                  onPressed: busy ? null : _handleSubmit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.pineGreen,
                    foregroundColor: AppColors.ivory,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 48),
                    shape: const CircleBorder(),
                  ),
                  child: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.ivory,
                          ),
                        )
                      : const Icon(Icons.arrow_upward_rounded, size: 22),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyChatState extends StatelessWidget {
  const _EmptyChatState({required this.role});

  final Role role;

  @override
  Widget build(BuildContext context) {
    final counterpart =
        role == Role.andinista ? 'el equipo de rescate' : 'el andinista';

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 48).clamp(
                0.0,
                double.infinity,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: const BoxDecoration(
                      color: AppColors.sageTint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 24,
                      color: AppColors.pineGreen,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Sin mensajes todavía',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: Text(
                      'Coordina directamente con $counterpart. Los avisos del sistema aparecerán aquí.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MessageTile extends StatelessWidget {
  const _MessageTile({
    required this.message,
    required this.currentRole,
    required this.showSenderHeader,
  });

  final ChatMessage message;
  final Role currentRole;
  final bool showSenderHeader;

  bool get _isSystem {
    final normalized = message.sender.trim().toLowerCase();
    return normalized == 'sistema' || normalized == 'system';
  }

  bool get _isMine {
    return message.sender.trim().toLowerCase() == currentRole.name;
  }

  String get _senderDisplay {
    final normalized = message.sender.trim().toLowerCase();
    return switch (normalized) {
      'andinista' => 'Andinista',
      'rescatista' => 'Rescatista',
      'sistema' || 'system' => 'Sistema',
      _ => message.sender,
    };
  }

  String _formatTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    if (_isSystem) {
      final lower = message.body.toLowerCase();
      final isCritical = lower.contains('alerta') ||
          lower.contains('confirmada') ||
          lower.contains('asistencia');

      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: isCritical ? AppColors.redTint : AppColors.surfaceSoft,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                isCritical
                    ? Icons.warning_amber_rounded
                    : Icons.check_circle_outline_rounded,
                size: 15,
                color: isCritical ? AppColors.emergencyRed : AppColors.pineGreen,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  '${message.body}  ·  ${_formatTime(message.createdAt)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isCritical
                        ? AppColors.emergencyRed
                        : AppColors.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment:
          _isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (showSenderHeader && !_isMine)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 4),
            child: Text(
              _senderDisplay,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.inkMuted,
              ),
            ),
          ),
        Align(
          alignment: _isMine ? Alignment.centerRight : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.78,
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(15, 11, 15, 10),
              decoration: BoxDecoration(
                color: _isMine ? AppColors.pineGreen : AppColors.surfacePure,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(_isMine ? 18 : 5),
                  bottomRight: Radius.circular(_isMine ? 5 : 18),
                ),
                border: _isMine
                    ? null
                    : Border.all(color: AppColors.dividerSubtle, width: 1),
              ),
              child: Column(
                crossAxisAlignment: _isMine
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                children: [
                  Text(
                    message.body,
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 14.5,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                      color: _isMine ? AppColors.ivory : AppColors.graphite,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(message.createdAt),
                    style: AppTheme.telemetryMono(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: _isMine
                          ? AppColors.inkOnDarkMuted
                          : AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
