import 'package:equatable/equatable.dart';

import '../models/conversation_model.dart';
import '../models/message_model.dart';

enum ConversationListStatus {
  loading,
  loaded,
  empty,
  error,
}

class ConversationListState extends Equatable {
  final ConversationListStatus status;
  final List<ConversationModel> conversations;

  const ConversationListState({
    this.status = ConversationListStatus.loading,
    this.conversations = const [],
  });

  ConversationListState copyWith({
    ConversationListStatus? status,
    List<ConversationModel>? conversations,
  }) {
    return ConversationListState(
      status: status ?? this.status,
      conversations:
          conversations ?? this.conversations,
    );
  }

  @override
  List<Object?> get props => [
        status,
        conversations,
      ];
}

enum ChatThreadStatus {
  loading,
  loaded,
  error,
}

class ChatThreadState extends Equatable {
  final ChatThreadStatus status;
  final List<MessageModel> messages;
  final bool isSending;

  const ChatThreadState({
    this.status = ChatThreadStatus.loading,
    this.messages = const [],
    this.isSending = false,
  });

  ChatThreadState copyWith({
    ChatThreadStatus? status,
    List<MessageModel>? messages,
    bool? isSending,
  }) {
    return ChatThreadState(
      status: status ?? this.status,
      messages:
          messages ?? this.messages,
      isSending:
          isSending ?? this.isSending,
    );
  }

  @override
  List<Object?> get props => [
        status,
        messages,
        isSending,
      ];
}