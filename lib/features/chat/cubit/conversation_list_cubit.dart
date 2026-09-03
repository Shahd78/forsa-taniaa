import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/conversation_model.dart';
import 'chat_state.dart';

class ConversationListCubit
    extends Cubit<ConversationListState> {

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  StreamSubscription<
      QuerySnapshot<Map<String, dynamic>>>?
      _subscription;

  ConversationListCubit({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore =
            firestore ?? FirebaseFirestore.instance,
        _auth =
            auth ?? FirebaseAuth.instance,
        super(const ConversationListState());

  void listenToConversations() {
    final uid = _auth.currentUser?.uid;

    if (uid == null) {
      emit(
        state.copyWith(
          status: ConversationListStatus.empty,
        ),
      );
      return;
    }

    _subscription?.cancel();

    _subscription = _firestore
        .collection('conversations')
        .where(
          'participants',
          arrayContains: uid,
        )
        .snapshots()
        .listen(
      (snapshot) {

        final conversations = snapshot.docs
            .map(
              (doc) => ConversationModel.fromMap(
                doc.data(),
                doc.id,
              ),
            )
            .toList();

        conversations.sort(
          (a, b) =>
              b.lastMessageAt.compareTo(
            a.lastMessageAt,
          ),
        );

        emit(
          state.copyWith(
            status: conversations.isEmpty
                ? ConversationListStatus.empty
                : ConversationListStatus.loaded,
            conversations: conversations,
          ),
        );
      },
      onError: (error) {
        print('CHAT LIST ERROR: $error');

        emit(
          state.copyWith(
            status: ConversationListStatus.error,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}