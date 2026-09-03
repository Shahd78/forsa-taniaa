import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../home/models/product_model.dart';
import 'product_details_state.dart';

class ConversationStartException
    implements Exception {

  final String message;

  ConversationStartException(
    this.message,
  );

  @override
  String toString() => message;
}

class ProductDetailsCubit
    extends Cubit<ProductDetailsState> {

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  ProductDetailsCubit({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore =
            firestore ?? FirebaseFirestore.instance,
        _auth =
            auth ?? FirebaseAuth.instance,
        super(
          const ProductDetailsState(),
        );

  Future<void> checkIfFavorite(
    String productId,
  ) async {

    final uid =
        _auth.currentUser?.uid;

    if (uid == null) return;

    try {

      final doc = await _firestore
          .collection('users')
          .doc(uid)
          .collection('favorites')
          .doc(productId)
          .get();

      emit(
        state.copyWith(
          isFavorite: doc.exists,
        ),
      );

    } catch (_) {}
  }

  Future<void> toggleFavorite(
    ProductModel product,
  ) async {

    final uid =
        _auth.currentUser?.uid;

    if (uid == null ||
        state.isTogglingFavorite) {
      return;
    }

    emit(
      state.copyWith(
        isTogglingFavorite: true,
      ),
    );

    final ref = _firestore
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(product.id);

    try {

      if (state.isFavorite) {
        await ref.delete();
      } else {
        await ref.set({
          'productId': product.id,
          'addedAt':
              DateTime.now()
                  .toIso8601String(),
        });
      }

      emit(
        state.copyWith(
          isFavorite:
              !state.isFavorite,
          isTogglingFavorite: false,
        ),
      );

    } catch (_) {

      emit(
        state.copyWith(
          isTogglingFavorite: false,
        ),
      );
    }
  }

  
  
  

  Future<String> startOrGetConversation(
    ProductModel product,
  ) async {

    if (state.isStartingConversation) {
      throw ConversationStartException(
        'Already starting a conversation.',
      );
    }

    final uid =
        _auth.currentUser?.uid;

    if (uid == null) {
      throw ConversationStartException(
        'You need to be signed in to chat with a seller.',
      );
    }

    if (uid == product.sellerId) {
      throw ConversationStartException(
        'You cannot chat with yourself.',
      );
    }

    emit(
      state.copyWith(
        isStartingConversation: true,
      ),
    );

    try {

      
      
      
      
      
      

      final query = await _firestore
          .collection('conversations')
          .where(
            'participants',
            arrayContains: uid,
          )
          .get();

      for (final doc in query.docs) {

        final data = doc.data();

        final participants =
            List<String>.from(
          data['participants'] ?? [],
        );

        if (participants.contains(
              product.sellerId,
            ) &&
            participants.length == 2) {

          return doc.id;
        }
      }

      
      
      

      final docRef =
          _firestore
              .collection('conversations')
              .doc();

      await docRef.set({

        
        
        

        'participants': [
          uid,
          product.sellerId,
        ],

        'lastMessage': '',

        'lastMessageAt':
            DateTime.now()
                .toIso8601String(),

        'unreadForBuyer': 0,

        'unreadForSeller': 0,
      });

      return docRef.id;

    } on FirebaseException catch (e) {

      throw ConversationStartException(
        e.code == 'permission-denied'
            ? 'You don\'t have permission to start this chat.'
            : 'Unable to start the chat right now. Please try again.',
      );

    } catch (_) {

      throw ConversationStartException(
        'Unable to start the chat right now. Please try again.',
      );

    } finally {

      emit(
        state.copyWith(
          isStartingConversation: false,
        ),
      );
    }
  }
}