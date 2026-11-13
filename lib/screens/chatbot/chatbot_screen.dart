import 'package:flutter/material.dart';
import '../../core/models/chat_message_model.dart';
import '../../core/services/chatbot_service.dart';
import '../../core/theme/theme.dart';
import '../../widgets/chatbot/chat_bubble.dart';
import '../../widgets/common/app_top_bar.dart';

class ChatbotScreen extends StatefulWidget {
  final ChatbotService? chatbotService;
  final bool isDosen;

  const ChatbotScreen({
    super.key,
    this.chatbotService,
    this.isDosen = false,
  });

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  late final ChatbotService _service;
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  bool _isTyping = false;

  late final List<String> _quickPrompts;

  @override
  void initState() {
    super.initState();
    _service = widget.chatbotService ??
        ChatbotService(
          personaRole: widget.isDosen
              ? ChatbotPersonaRole.dosen
              : ChatbotPersonaRole.mahasiswa,
        );

    _quickPrompts = widget.isDosen
        ? const [
            'Buat kisi-kisi soal UTS Metode Numerik',
            'Susun rubrik penilaian tugas pemrograman',
            'Bantu buat draf pengumuman kelas di LMS',
            'Rekomendasi silabus 16 pertemuan',
          ]
        : const [
            'Jelaskan konsep Metode Numerik',
            'Tips manajemen waktu belajar kuliah',
            'Bantu buat kerangka tugas & makalah',
            'Bagaimana cara belajar efektif jelang UAS?',
          ];

    // Initial greeting from AI
    _messages.add(
      ChatMessage(
        text: widget.isDosen
            ? 'Halo Bapak/Ibu Dosen! 👋 Saya Asisten AI Akademik UNWAHAS khusus Pengajar.\n\n'
                'Ada yang bisa saya bantu terkait penyusunan RPS, kisi-kisi soal ujian, pembuatan rubrik penilaian tugas, atau materi silabus perkuliahan hari ini?'
            : 'Halo! 👋 Saya Asisten AI Akademik Universitas Wahid Hasyim (UNWAHAS).\n\n'
                'Ada materi perkuliahan, silabus, atau tugas yang ingin kamu tanyakan hari ini?',
        isUser: false,
      ),
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    if (widget.chatbotService == null) {
      _service.dispose();
    }
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleSendMessage([String? customPrompt]) async {
    final text = customPrompt ?? _textController.text.trim();
    if (text.isEmpty || _isTyping) return;

    if (customPrompt == null) {
      _textController.clear();
    }

    final userMessage = ChatMessage(text: text, isUser: true);

    setState(() {
      _messages.add(userMessage);
      _isTyping = true;
    });

    _scrollToBottom();

    try {
      final responseText = await _service.sendMessage(
        prompt: text,
        history: _messages,
      );

      if (!mounted) return;

      setState(() {
        _messages.add(
          ChatMessage(
            text: responseText,
            isUser: false,
          ),
        );
        _isTyping = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          ChatMessage(
            text: 'Terjadi kendala saat menghubungi asisten AI: $e',
            isUser: false,
            isError: true,
          ),
        );
        _isTyping = false;
      });
    }

    _scrollToBottom();
  }

  void _confirmResetChat() {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: const RoundedRectangleBorder(borderRadius: AppDimensions.roundedLg),
          title: Text('Bersihkan Percakapan?', style: AppTypography.h2),
          content: Text(
            'Riwayat tanya-jawab sesi ini akan dihapus dan dimulai dari awal.',
            style: AppTypography.bodyMd,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(
                'Batal',
                style: AppTypography.labelMd.copyWith(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                setState(() {
                  _messages.clear();
                  _messages.add(
                    ChatMessage(
                      text: widget.isDosen
                          ? 'Sesi baru dimulai. Ada rancangan perkuliahan atau tugas yang ingin didiskusikan Bapak/Ibu Dosen?'
                          : 'Sesi percakapan baru dimulai. Ada yang bisa saya bantu terkait perkuliahanmu?',
                      isUser: false,
                    ),
                  );
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Text('Mulai Ulang', style: AppTypography.labelMd.copyWith(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleText = widget.isDosen ? 'Asisten AI Dosen UNWAHAS' : 'Asisten AI UNWAHAS';
    final subtitleText = widget.isDosen ? 'Konsultan Akademik & RPS • Online' : 'Gemini 3.8 Flash • Online';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppTopBar(
        title: titleText,
        subtitle: subtitleText,
        showBack: true,
        onBack: () => Navigator.of(context).pop(),
        trailingActions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 22, color: AppColors.textSecondary),
            tooltip: 'Mulai Ulang Chat',
            onPressed: _confirmResetChat,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Divider bar
            Container(height: 1, color: AppColors.border),

            // Messages List Area
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  return ChatBubble(message: _messages[index]);
                },
              ),
            ),

            // Typing Indicator
            if (_isTyping)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Asisten AI sedang berpikir...',
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.textSecondary,
                              fontStyle: FontStyle.italic,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Quick Prompts Chips Carousel
            Container(
              height: 40,
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppDimensions.screenMargin),
                physics: const BouncingScrollPhysics(),
                itemCount: _quickPrompts.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final prompt = _quickPrompts[index];
                  return ActionChip(
                    label: Text(prompt),
                    labelStyle: AppTypography.labelSm.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                    backgroundColor: AppColors.primarySubtle,
                    side: BorderSide(color: AppColors.primary.withAlpha(60)),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppDimensions.roundedFull,
                    ),
                    onPressed: _isTyping ? null : () => _handleSendMessage(prompt),
                  );
                },
              ),
            ),

            // Bottom Input Bar
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.screenMargin,
                vertical: 10,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(
                  top: BorderSide(color: AppColors.border, width: 0.8),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TextField(
                        controller: _textController,
                        maxLines: 4,
                        minLines: 1,
                        textCapitalization: TextCapitalization.sentences,
                        style: AppTypography.bodyMd,
                        decoration: InputDecoration(
                          hintText: widget.isDosen
                              ? 'Tanyakan RPS, soal ujian, atau rubrik tugas...'
                              : 'Tanyakan sesuatu tentang kuliahmu...',
                          hintStyle: AppTypography.bodySm.copyWith(
                            color: AppColors.textSecondary.withAlpha(180),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                        onSubmitted: (val) => _handleSendMessage(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_upward_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      tooltip: 'Kirim Pesan',
                      onPressed: _isTyping ? null : () => _handleSendMessage(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
