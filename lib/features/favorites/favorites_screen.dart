import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/styles/app_colors.dart';
import '../../core/widgets/loading_indicator.dart';
import '../home/models/product_model.dart';
import '../home/widgets/product_card.dart';
import '../product_details/product_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? Colors.black : Colors.white;

    final textColor =
        isDark ? Colors.white : const Color(0xFF6B3F3F);

    final secondaryTextColor =
        isDark ? Colors.white70 : const Color(0xFF6B3F3F);

    return Scaffold(
      backgroundColor: backgroundColor,

      
      appBar: AppBar(
        backgroundColor: AppColors.bubbleMine,
        elevation: 0,
        title: const Text(
          'Favorites',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      
      body: uid == null
          ? Center(
              child: Text(
                'Log in to view favorites',
                style: TextStyle(
                  color: textColor,
                ),
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .collection('favorites')
                  .snapshots(),

              builder: (context, favSnapshot) {
                if (!favSnapshot.hasData) {
                  return const LoadingIndicator();
                }

                final productIds = favSnapshot.data!.docs
                    .map((d) => d.id)
                    .toList();

                
                if (productIds.isEmpty) {
                  return Center(
                    child: Text(
                      'No favorite products yet',
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 16,
                      ),
                    ),
                  );
                }

                
                return FutureBuilder<List<ProductModel>>(
                  future: _fetchProducts(productIds),

                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const LoadingIndicator();
                    }

                    final products = snapshot.data!;

                    if (products.isEmpty) {
                      return Center(
                        child: Text(
                          'No favorite products yet',
                          style: TextStyle(
                            color: secondaryTextColor,
                          ),
                        ),
                      );
                    }

                    return GridView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: products.length,

                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.7,
                      ),

                      itemBuilder: (context, index) {
                        final product = products[index];

                        return ProductCard(
                          product: product,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailsScreen(
                                  product: product,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
    );
  }

  Future<List<ProductModel>> _fetchProducts(
    List<String> ids,
  ) async {
    final futures = ids.map(
      (id) => FirebaseFirestore.instance
          .collection('products')
          .doc(id)
          .get(),
    );

    final docs = await Future.wait(futures);

    return docs
        .where((doc) => doc.exists)
        .map(
          (doc) => ProductModel.fromMap(
            doc.data()!,
            doc.id,
          ),
        )
        .toList();
  }
}