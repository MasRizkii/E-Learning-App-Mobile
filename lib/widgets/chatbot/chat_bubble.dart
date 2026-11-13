import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/chat_message_model.dart';
import '../../core/theme/theme.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;

  const ChatBubble({
    super.key,
    required this.message,
  });

  String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final isError = message.isError;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.only(right: 8, bottom: 2),
              decoration: BoxDecoration(
                color: isError ? AppColors.errorBg : AppColors.primarySubtle,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isError ? AppColors.error : AppColors.primary.withAlpha(80),
                  width: 1.2,
                ),
              ),
              child: Icon(
                isError ? Icons.error_outline_rounded : Icons.smart_toy_rounded,
                size: 18,
                color: isError ? AppColors.error : AppColors.primaryDark,
              ),
            ),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: () {
                Clipboard.setData(ClipboardData(text: message.text));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pesan disalin ke papan klip'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.76,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isUser
                      ? AppColors.primary
                      : (isError ? const Color(0xFFFEE2E2) : AppColors.surface),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(AppDimensions.radiusMd),
                    topRight: const Radius.circular(AppDimensions.radiusMd),
                    bottomLeft: Radius.circular(isUser ? AppDimensions.radiusMd : 2),
                    bottomRight: Radius.circular(isUser ? 2 : AppDimensions.radiusMd),
                  ),
                  border: isUser
                      ? null
                      : Border.all(
                          color: isError ? AppColors.error : AppColors.border,
                          width: 1,
                        ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment:
                      isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.text,
                      style: AppTypography.bodyMd.copyWith(
                        color: isUser
                            ? Colors.white
                            : (isError ? const Color(0xFF991B1B) : AppColors.textPrimary),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatTime(message.timestamp),
                      style: AppTypography.labelSm.copyWith(
                        fontSize: 10,
                        color: isUser
                            ? Colors.white.withAlpha(200)
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isUser) ...[
            Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.only(left: 8, bottom: 2),
              decoration: const BoxDecoration(
                color: AppColors.primaryDark,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
