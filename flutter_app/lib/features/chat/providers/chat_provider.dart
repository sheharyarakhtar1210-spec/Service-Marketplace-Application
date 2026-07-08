import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace/core/models/chat_message_model.dart';
import 'package:service_marketplace/core/providers/firebase_providers.dart';

final chatHistoryProvider =
    StreamProvider.autoDispose.family<List<ChatMessageModel>, String>(
  (ref, bookingId) {
    final repo = ref.watch(chatRepositoryProvider);
    return repo.streamMessages(bookingId).map(
          (data) => data.map((e) => ChatMessageModel.fromJson(e)).toList(),
        );
  },
);
