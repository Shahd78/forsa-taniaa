import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/message_model.dart';
import 'chat_state.dart';

class ChatThreadCubit extends Cubit<ChatThreadState> {
  final String conversationId;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  StreamSubscription<QuerySnapshot>?
      _subscription;

  ChatThreadCubit({
    required this.conversationId,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore =
            firestore ?? FirebaseFirestore.instance,
        _auth =
            auth ?? FirebaseAuth.instance,
        super(const ChatThreadState());

  void listenToMessages() {
    _subscription?.cancel();

    _subscription = _firestore
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy(
          'createdAt',
          descending: false,
        )
        .snapshots()
        .listen(
      (snapshot) {

        final messages = snapshot.docs
            .map(
              (doc) => MessageModel.fromMap(
                doc.data(),
                doc.id,
              ),
            )
            .toList();

        emit(
          state.copyWith(
            status: ChatThreadStatus.loaded,
            messages: messages,
          ),
        );
      },
      onError: (_) {
        emit(
          state.copyWith(
            status: ChatThreadStatus.error,
          ),
        );
      },
    );
  }

  Future<bool> sendMessage(
    String text,
  ) async {

    final uid = _auth.currentUser?.uid;

    final trimmed = text.trim();

    if (uid == null ||
        trimmed.isEmpty ||
        state.isSending) {
      return false;
    }

    emit(
      state.copyWith(
        isSending: true,
      ),
    );

    final conversationRef =
        _firestore
            .collection('conversations')
            .doc(conversationId);

    final message = MessageModel(
      id: '',
      senderId: uid,
      text: trimmed,
      createdAt: DateTime.now(),
    );

    try {

      

      await conversationRef
          .collection('messages')
          .add(
            message.toMap(),
          );

      

      final conversationSnapshot =
          await conversationRef.get();

      final conversationData =
          conversationSnapshot.data();

      if (conversationData != null) {

        final participants =
            List<String>.from(
          conversationData['participants'] ?? [],
        );

        if (participants.length >= 2) {

          final buyerId =
              participants[0];

          final sellerId =
              participants[1];

          

          final isBuyer = uid == buyerId;

          await conversationRef.update({

            'lastMessage': trimmed,

            'lastMessageAt':
                DateTime.now()
                    .toIso8601String(),

            if (isBuyer)
              'unreadForSeller':
                  FieldValue.increment(1),

            if (!isBuyer)
              'unreadForBuyer':
                  FieldValue.increment(1),
          });
        }
      }

      emit(
        state.copyWith(
          isSending: false,
        ),
      );

      return true;

    } catch (e) {

      print(
        'SEND MESSAGE ERROR: $e',
      );

      emit(
        state.copyWith(
          isSending: false,
        ),
      );

      return false;
    }
  }

  Future<void> markMessagesAsRead() async {

    final uid =
        _auth.currentUser?.uid;

    if (uid == null) return;

    try {

      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .update({

        
        'unreadForBuyer':
            FieldValue.increment(0),

        'unreadForSeller':
            FieldValue.increment(0),
      });

      final conversation =
          await _firestore
              .collection('conversations')
              .doc(conversationId)
              .get();

      final data = conversation.data();

      if (data == null) return;

      final participants =
          List<String>.from(
        data['participants'] ?? [],
      );

      if (participants.length < 2) {
        return;
      }

      final buyerId =
          participants[0];

      final sellerId =
          participants[1];

      await _firestore
          .collection('conversations')
          .doc(conversationId)
          .update({

        if (uid == buyerId)
          'unreadForBuyer': 0,

        if (uid == sellerId)
          'unreadForSeller': 0,
      });

    } catch (e) {
      print(
        'MARK READ ERROR: $e',
      );
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}