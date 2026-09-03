import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import '../../home/models/product_model.dart';
import 'product_creation_state.dart';

class ProductCreationCubit extends Cubit<ProductCreationState> {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  final String _cloudName = 'gji7edym';
  final String _uploadPreset = 'forsa_tania_preset';

  ProductCreationCubit({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        super(const ProductCreationState());

 
  Future<String> _uploadToCloudinary(File imageFile) async {
    final url = Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/image/upload');

    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

    final response = await request.send();

    if (response.statusCode == 200 || response.statusCode == 201) {
      final responseData = await response.stream.bytesToString();
      final json = jsonDecode(responseData);
      return json['secure_url'] as String;
    } else {
      final responseData = await response.stream.bytesToString();
      print('Cloudinary Error: $responseData');
      throw Exception('Image upload to Cloudinary failed');
    }
  }

  Future<void> publishProduct({
    required List<File> images,
    required String title,
    required String category,
    required double price,
    required bool negotiable,
    required String description,
    required ProductCondition condition,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      emit(state.copyWith(status: ProductCreationStatus.error, errorMessage: 'Please log in first'));
      return;
    }

    emit(state.copyWith(status: ProductCreationStatus.uploading));
    try {
      final docRef = _firestore.collection('products').doc();
      final imageUrls = <String>[];

    
      for (var file in images) {
        final url = await _uploadToCloudinary(file);
        imageUrls.add(url);
      }

      final product = ProductModel(
        id: docRef.id,
        sellerId: user.uid,
        sellerName: user.displayName ?? 'Second Chance user',
        sellerPhotoUrl: user.photoURL,
        title: title,
        category: category,
        price: price,
        negotiable: negotiable,
        description: description,
        condition: condition,
        images: imageUrls,
        createdAt: DateTime.now(),
      );

      
      await docRef.set(product.toMap());
      emit(state.copyWith(status: ProductCreationStatus.success));
    } catch (e) {
      print('Error: $e');
      emit(state.copyWith(
        status: ProductCreationStatus.error,
        errorMessage: 'Unable to publish product: ${e.toString()}',
      ));
    }
  }
}