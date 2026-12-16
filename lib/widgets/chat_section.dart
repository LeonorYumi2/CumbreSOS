import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../models/session.dart';
import 'expedition_panel.dart';

/// Sección de chat cronológico compartida entre andinista y rescatista.
///
/// Diferencia visualmente mensajes propios, mensajes recibidos y mensajes
/// automáticos del sistema, respetando teclado, padding y pantallas pequeñas.
class ChatSection extends StatefulWidget {
  const ChatSection({
    super.key,
    required this.currentRole,
    required this.messages,
    required this.onSend,
    this.isSending = false,
    this.errorMessage,
  });

  final Role currentRole;
  final List<ChatMessage> messages;
  final Future<void> Function(String body) onSend;
  final bool isSending;
  final String? errorMessage;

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
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  itemCount: widget.messages.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final msg = widget.messages[index];
                    return _MessageTile(
                      message: msg,
                      currentRole: widget.currentRole,
                    );
                  },
                ),
        ),
        Container(
          decoration: const BoxDecoration(
            color: AppColors.surfacePanel,
            border: Border(
              top: BorderSide(color: AppColors.borderSubtle, width: 1),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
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
                  decoration: const InputDecoration(
                    hintText: 'Escribir mensaje de coordinación...',
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                width: 48,
                child: FilledButton(
                  onPressed: busy ? null : _handleSubmit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.forestGreen,
                    foregroundColor: AppColors.inkOnDark,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(48, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                  ),
                  child: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.inkOnDark,
                          ),
                        )
                      : const Icon(Icons.send_rounded, size: 20),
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
        role == Role.andinista ? 'el rescatista' : 'el andinista';

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 40).clamp(0.0, double.infinity),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: const Icon(
                      Icons.forum_outlined,
                      size: 28,
                      color: AppColors.forestGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Sin mensajes todavía',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Envía un mensaje para comunicarte con $counterpart. Las alertas automáticas del sistema también aparecerán aquí.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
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
  });

  final ChatMessage message;
  final Role currentRole;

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

      final bgColor = isCritical ? AppColors.redTint : AppColors.surfaceMuted;
      final borderColor =
          isCritical ? AppColors.alertRed : AppColors.borderStrong;
      final accentColor =
          isCritical ? AppColors.alertRed : AppColors.forestGreen;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          border: Border.all(color: borderColor.withValues(alpha: 0.7)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isCritical ? Icons.sos_rounded : Icons.verified_user_outlined,
              size: 18,
              color: accentColor,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'MENSAJE DEL SISTEMA',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: accentColor,
                        ),
                      ),
                      Text(
                        _formatTime(message.createdAt),
                        style: AppTheme.telemetryMono(
                          fontSize: 11,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message.body,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.inkPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final alignment = _isMine ? Alignment.centerRight : Alignment.centerLeft;
    final bubbleColor =
        _isMine ? AppColors.forestGreen : AppColors.surfacePanel;
    final textColor = _isMine ? AppColors.inkOnDark : AppColors.inkPrimary;
    final metaColor = _isMine ? AppColors.inkOnDarkMuted : AppColors.inkMuted;

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(AppTheme.radiusMd),
              topRight: const Radius.circular(AppTheme.radiusMd),
              bottomLeft: Radius.circular(
                _isMine ? AppTheme.radiusMd : 2,
              ),
              bottomRight: Radius.circular(
                _isMine ? 2 : AppTheme.radiusMd,
              ),
            ),
            border: _isMine
                ? null
                : Border.all(color: AppColors.borderSubtle, width: 1),
          ),
          child: Column(
            crossAxisAlignment:
                _isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _isMine ? 'Tú · $_senderDisplay' : _senderDisplay,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: metaColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatTime(message.createdAt),
                    style: AppTheme.telemetryMono(
                      fontSize: 10,
                      color: metaColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                message.body,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.38,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
