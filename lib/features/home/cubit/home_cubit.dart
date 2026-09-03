import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/product_model.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final FirebaseFirestore _firestore;
  StreamSubscription<QuerySnapshot>? _subscription;

  HomeCubit({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        super(const HomeState());

  void listenToFeed() {
    emit(state.copyWith(status: HomeStatus.loading));
    _subscription?.cancel();
    

    _subscription = _firestore
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snapshot) {
      final products = snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();

      emit(state.copyWith(
        status: products.isEmpty ? HomeStatus.empty : HomeStatus.loaded,
        products: products,
      ));
    }, onError: (error, stackTrace) {
      print('Error fetching products: $error');
      print('StackTrace: $stackTrace');
      emit(state.copyWith(
        status: HomeStatus.error,
        errorMessage: 'Unable to load products: ${error.toString()}',
      ));
    });
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
