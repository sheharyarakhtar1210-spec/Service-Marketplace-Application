import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';
import 'package:service_marketplace/core/theme/app_theme.dart';
import 'package:service_marketplace/core/widgets/veylo_input.dart';
import 'package:service_marketplace/features/auth/providers/auth_provider.dart';
import 'package:service_marketplace/features/bookings/providers/bookings_provider.dart';
import 'package:service_marketplace/features/chat/providers/chat_provider.dart';

class ChatThreadScreen extends ConsumerStatefulWidget {
  const ChatThreadScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends ConsumerState<ChatThreadScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final bookingAsync = ref.watch(bookingDetailProvider(widget.bookingId));
    final messagesAsync = ref.watch(chatHistoryProvider(widget.bookingId));

    return Scaffold(
      appBar: AppBar(
        title: Text('Booking #${widget.bookingId}'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (msgs) {
                if (msgs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline, size: 64, color: AppTheme.outlineVariant),
                        const SizedBox(height: 16),
                        Text(
                          'No messages yet',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppTheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Send a message to start the conversation',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppTheme.outline,
                              ),
                        ),
                      ],
                    ),
                  );
                }
                
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  itemCount: msgs.length,
                  itemBuilder: (context, i) {
                    final m = msgs[i];
                    final mine = auth is AuthAuthenticated &&
                        auth.user.id == m.senderId.toString();
                        
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
                        children: [
                          if (!mine) ...[
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: AppTheme.primaryContainer,
                              child: const Icon(Icons.person, size: 20, color: AppTheme.primary),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: mine ? AppTheme.primary : AppTheme.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(16).copyWith(
                                  bottomRight: mine ? const Radius.circular(4) : const Radius.circular(16),
                                  bottomLeft: !mine ? const Radius.circular(4) : const Radius.circular(16),
                                ),
                                border: mine ? null : Border.all(color: AppTheme.outlineVariant.withOpacity(0.5)),
                                boxShadow: mine ? null : [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                m.content,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: mine ? AppTheme.onPrimary : AppTheme.onSurface,
                                    ),
                              ),
                            ),
                          ),
                          if (mine) const SizedBox(width: 24), // Keep space for avatar consistency
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
          
          // Input Area
          bookingAsync.when(
            data: (b) {
              if (auth is! AuthAuthenticated) {
                return const SizedBox.shrink();
              }
              final receiver = auth.user.id == b.clientId.toString()
                  ? b.providerId
                  : b.clientId;
                  
              return Container(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.of(context).padding.bottom + 16,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  border: Border(top: BorderSide(color: AppTheme.outlineVariant.withOpacity(0.5))),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: VeyloInput(
                        controller: _text,
                        hintText: 'Type a message...',
                        maxLines: null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: const BoxDecoration(
                        color: AppTheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: AppTheme.onPrimary),
                        onPressed: () async {
                          final body = _text.text.trim();
                          if (body.isEmpty) return;
                          try {
                            await ref.read(chatRepositoryProvider).sendMessage(
                                  bookingId: widget.bookingId,
                                  senderId: auth.user.id,
                                  senderName: auth.user.name,
                                  text: body,
                                );
                            _text.clear();
                            // stream auto-updates
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$e'),
                                backgroundColor: AppTheme.error,
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
