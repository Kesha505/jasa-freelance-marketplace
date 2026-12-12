import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/message_model.dart';
import '../providers/app_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/order_provider.dart';
import '../services/business_rules.dart';
import '../theme/app_theme.dart';
import '../widgets/state_view.dart';

/// Layar chat sederhana per pesanan untuk komunikasi Pembeli dan Freelancer.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      if (!mounted) {
        return;
      }
      await context.read<ChatProvider>().loadMessages(widget.orderId);
      _scrollToBottom(jump: true);
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }
      final target = _scrollController.position.maxScrollExtent;
      if (jump) {
        _scrollController.jumpTo(target);
      } else {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final app = context.read<AppProvider>();
    final role = app.role;
    final senderName = app.userName;
    if (role == null || senderName == null || senderName.isEmpty) {
      return;
    }

    final chat = context.read<ChatProvider>();
    final orders = context.read<OrderProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final error = await chat.sendMessage(
      orderId: widget.orderId,
      role: role,
      senderName: senderName,
      content: _messageController.text,
    );
    if (!mounted) {
      return;
    }
    if (error != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    _messageController.clear();
    _formKey.currentState?.reset();
    _scrollToBottom();
    // Sinkronkan juga riwayat aktivitas pada Detail Pesanan.
    await orders.loadOrders(showLoading: false);
  }

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrderProvider>().orderById(widget.orderId);
    final chat = context.watch<ChatProvider>();
    final activeRole = context.watch<AppProvider>().role;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text('Chat Pesanan #${widget.orderId}'),
            if (order != null)
              Text(
                order.serviceTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                    ),
              ),
          ],
        ),
      ),
      body: Column(
        children: <Widget>[
          Expanded(child: _buildMessages(chat, activeRole)),
          _buildInputBar(chat),
        ],
      ),
    );
  }

  Widget _buildMessages(ChatProvider chat, UserRole? activeRole) {
    if (chat.isLoading) {
      return Align(
        alignment: Alignment.topCenter,
        child: StateView.loading(
          title: 'Memuat chat',
          message: 'Mengambil riwayat percakapan pesanan.',
        ),
      );
    }
    if (chat.hasError) {
      return Align(
        alignment: Alignment.topCenter,
        child: StateView.error(
          message: chat.errorMessage ?? 'Terjadi kesalahan.',
          onRetry: () => chat.loadMessages(widget.orderId),
        ),
      );
    }
    if (chat.isEmpty) {
      return Align(
        alignment: Alignment.topCenter,
        child: StateView.empty(
          title: 'Belum ada pesan',
          message:
              'Mulai percakapan dengan pihak terkait mengenai pesanan ini.',
          icon: Icons.chat_bubble_outline,
        ),
      );
    }

    final myRoleDb = activeRole == UserRole.buyer ? 'buyer' : 'freelancer';

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: chat.messages.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final msg = chat.messages[index];
        final isMine = msg.senderRole == myRoleDb;
        return _ChatBubble(message: msg, isMine: isMine);
      },
    );
  }

  Widget _buildInputBar(ChatProvider chat) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Form(
          key: _formKey,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: TextFormField(
                  controller: _messageController,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.send,
                  onFieldSubmitted: (_) => chat.isSending ? null : _send(),
                  decoration: InputDecoration(
                    hintText: 'Tulis pesan...',
                    isDense: true,
                    fillColor: AppColors.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: const BorderSide(
                        color: AppColors.accent,
                        width: 1.5,
                      ),
                    ),
                  ),
                  validator: BusinessRules.validasiPesanChat,
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 46,
                child: FilledButton(
                  onPressed: chat.isSending ? null : _send,
                  style: FilledButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(46, 46),
                  ),
                  child: const Icon(Icons.send_outlined, size: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message, required this.isMine});

  final MessageModel message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isBuyer = message.senderRole == 'buyer';
    final roleLabel = isBuyer ? 'Pembeli' : 'Freelancer';

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isMine ? AppColors.accent : AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            border: Border.all(
              color: isMine ? AppColors.accent : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${message.senderName} ($roleLabel)',
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: isMine
                      ? AppColors.surface.withValues(alpha: 0.88)
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                message.content,
                style: textTheme.bodyMedium?.copyWith(
                  color: isMine ? AppColors.surface : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                BusinessRules.formatTanggalWaktu(message.sentAt),
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 10.5,
                  color: isMine
                      ? AppColors.surface.withValues(alpha: 0.78)
                      : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
