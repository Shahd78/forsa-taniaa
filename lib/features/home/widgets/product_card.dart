import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/styles/app_text_styles.dart';
import '../models/product_model.dart';

class ProductCard extends StatefulWidget {
  final ProductModel product;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isLoading = false;

  final _uid = FirebaseAuth.instance.currentUser?.uid;

  
  
  

  DocumentReference<Map<String, dynamic>> get _favoriteRef =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(_uid)
          .collection('favorites')
          .doc(widget.product.id);

  
  
  

  Future<void> _toggleFavorite(bool isFavorite) async {
    if (_uid == null || _isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      if (isFavorite) {
        

        await _favoriteRef.delete();
      } else {
        

        await _favoriteRef.set({
          'addedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint('Favorite error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    
    
    

    if (_uid == null) {
      return _buildCard(context, false);
    }

    
    
    

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _favoriteRef.snapshots(),

      builder: (context, snapshot) {
        final isFavorite = snapshot.data?.exists ?? false;

        return _buildCard(context, isFavorite);
      },
    );
  }

  
  
  

  Widget _buildCard(
    BuildContext context,
    bool isFavorite,
  ) {
    return GestureDetector(
      onTap: widget.onTap,

      child: Container(
        color: Colors.transparent,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            
            
            

            Padding(
              padding: const EdgeInsets.only(
                left: 4,
                right: 4,
                bottom: 8,
              ),

              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.grey[200],

                    backgroundImage:
                        widget.product.sellerPhotoUrl != null &&
                                widget.product.sellerPhotoUrl!.isNotEmpty
                            ? CachedNetworkImageProvider(
                                widget.product.sellerPhotoUrl!,
                              )
                            : null,

                    child: widget.product.sellerPhotoUrl == null ||
                            widget.product.sellerPhotoUrl!.isEmpty
                        ? const Icon(
                            Icons.person,
                            size: 14,
                            color: Colors.grey,
                          )
                        : null,
                  ),

                  const SizedBox(width: 6),

                  Expanded(
                    child: Text(
                      widget.product.sellerName.isNotEmpty
                          ? widget.product.sellerName
                          : 'Second Chance user',

                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color:
                            Theme.of(context).brightness ==
                                    Brightness.dark
                                ? Colors.white
                                : const Color(0xFF6B3F3F),
                      ),

                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            
            
            

            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),

                child: Stack(
                  children: [
                    Positioned.fill(
                      child: widget.product.images.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl:
                                  widget.product.images.first,
                              fit: BoxFit.cover,

                              placeholder: (_, _) =>
                                  Container(
                                color:
                                    const Color(0xFFF5F5F5),
                              ),

                              errorWidget: (_, _, _) =>
                                  const Icon(
                                Icons.image_not_supported,
                              ),
                            )
                          : Container(
                              color:
                                  const Color(0xFFF5F5F5),
                            ),
                    ),

                    
                    
                    

                    Positioned(
                      top: 8,
                      right: 8,

                      child: GestureDetector(
                        onTap: _isLoading
                            ? null
                            : () =>
                                _toggleFavorite(isFavorite),

                        child: Container(
                          padding:
                              const EdgeInsets.all(6),

                          decoration: BoxDecoration(
                            color:
                                Colors.white.withOpacity(0.9),

                            shape: BoxShape.circle,

                            boxShadow: [
                              BoxShadow(
                                color:
                                    Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset:
                                    const Offset(0, 2),
                              ),
                            ],
                          ),

                          child: _isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,

                                  child:
                                      CircularProgressIndicator(
                                    strokeWidth: 2,

                                    valueColor:
                                        AlwaysStoppedAnimation<
                                            Color>(
                                      Colors.redAccent,
                                    ),
                                  ),
                                )
                              : Icon(
                                  isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,

                                  size: 18,
                                  color:
                                      Colors.redAccent,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 8),

            
            
            

            Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 4,
              ),

              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    widget.product.title,

                    style:
                        AppTextStyles.title.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),

                    maxLines: 1,
                    overflow:
                        TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,

                    children: [
                      Text(
                        '${widget.product.price.toStringAsFixed(0)} EGP',

                        style:
                            AppTextStyles.price.copyWith(
                          fontSize: 13,
                          color:
                               Theme.of(context).brightness ==
                                    Brightness.dark
                                ? Colors.white
                                : const Color(0xFF6B3F3F),
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),

                        decoration:
                            BoxDecoration(
                          color: widget.product.negotiable
                              ? Colors.green
                                  .withOpacity(0.1)
                              : Colors.grey
                                  .withOpacity(0.1),

                          borderRadius:
                              BorderRadius.circular(6),
                        ),

                        child: Text(
                          widget.product.negotiable
                              ? 'Negotiable'
                              : 'Fixed price',

                          style: TextStyle(
                            fontSize: 10,
                            fontWeight:
                                FontWeight.w600,

                            color:
                                widget.product.negotiable
                                    ? Colors.green[700]
                                    : Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}