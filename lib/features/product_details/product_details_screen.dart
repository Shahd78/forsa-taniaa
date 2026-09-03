import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/styles/app_colors.dart';
import '../../core/styles/app_text_styles.dart';
import '../chat/chat_screen.dart';
import '../home/models/product_model.dart';
import 'cubit/product_details_cubit.dart';
import 'cubit/product_details_state.dart';
import 'widgets/chat_button.dart';

class ProductDetailsScreen extends StatelessWidget {
  final ProductModel product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  Future<void> _onChatPressed(BuildContext context) async {
    final cubit = context.read<ProductDetailsCubit>();

    if (cubit.state.isStartingConversation) return;

    try {
      final conversationId =
          await cubit.startOrGetConversation(product);

      if (!context.mounted) return;

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            conversationId: conversationId,
            product: product,
          ),
        ),
      );
    } on ConversationStartException catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Something went wrong. Please try again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserUid =
        FirebaseAuth.instance.currentUser?.uid;

    final isMyProduct = currentUserUid != null &&
        product.sellerId == currentUserUid;

    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    

    final backgroundColor =
        isDark ? Colors.black : Colors.white;

    final textColor =
        isDark ? Colors.white : const Color(0xFF6B3F3F);

    final secondaryTextColor =
        isDark ? Colors.white70 : const Color(0xFF6B3F3F);

    final infoBackgroundColor =
        isDark ? const Color(0xFF242424) : AppColors.inputFill;

    return BlocProvider(
      create: (_) => ProductDetailsCubit()
        ..checkIfFavorite(product.id),

      child: Scaffold(
        backgroundColor: backgroundColor,

        body: SafeArea(
          child: Column(
            children: [

              
              
              

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      
                      
                      

                      Stack(
                        children: [

                          ClipPath(
                            clipper: BottomCurveClipper(),

                            child: Container(
                              height: 440,
                              color: infoBackgroundColor,

                              child: product.images.isNotEmpty
                                  ? PageView(
                                      children: product.images
                                          .map(
                                            (url) =>
                                                CachedNetworkImage(
                                              imageUrl: url,
                                              fit: BoxFit.cover,

                                              placeholder:
                                                  (_, _) =>
                                                      Container(
                                                color:
                                                    infoBackgroundColor,
                                              ),

                                              errorWidget:
                                                  (_, _, _) =>
                                                      const Center(
                                                child: Icon(
                                                  Icons
                                                      .image_not_supported,
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    )
                                  : Center(
                                      child: Icon(
                                        Icons
                                            .image_not_supported,
                                        size: 60,
                                        color:
                                            secondaryTextColor,
                                      ),
                                    ),
                            ),
                          ),

                          
                          
                          

                          Positioned(
                            top: 16,
                            left: 16,

                            child: CircleAvatar(
                              backgroundColor:
                                  isDark
                                      ? Colors.black
                                          .withOpacity(0.7)
                                      : Colors.white
                                          .withOpacity(0.9),

                              child: IconButton(
                                icon: Icon(
                                  Icons.arrow_back,
                                  color: isDark
                                      ? Colors.white
                                      : Colors.black,
                                ),

                                onPressed: () =>
                                    Navigator.of(context)
                                        .pop(),
                              ),
                            ),
                          ),
                        ],
                      ),

                      
                      
                      

                      Padding(
                        padding:
                            const EdgeInsets.all(20),

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [

                            

                            Text(
                              product.title,

                              style: AppTextStyles.heading2
                                  .copyWith(
                                color: textColor,
                              ),
                            ),

                            const SizedBox(height: 8),

                            

                            Row(
                              children: [

                                Text(
                                  '${product.price.toStringAsFixed(0)} EGP',

                                  style:
                                      AppTextStyles.price
                                          .copyWith(
                                    color: textColor,
                                  ),
                                ),

                                if (product.negotiable) ...[
                                  const SizedBox(width: 8),

                                  Text(
                                    '(Negotiable)',

                                    style: AppTextStyles
                                        .bodySecondary
                                        .copyWith(
                                      color:
                                          secondaryTextColor,
                                    ),
                                  ),
                                ],
                              ],
                            ),

                            const SizedBox(height: 16),

                            

                            Text(
                              'Description',

                              style: AppTextStyles.title
                                  .copyWith(
                                color: textColor,
                              ),
                            ),

                            const SizedBox(height: 6),

                            

                            Text(
                              product.description,

                              style: AppTextStyles.body
                                  .copyWith(
                                color: textColor,
                              ),
                            ),

                            const SizedBox(height: 16),

                            

                            Text(
                              product.condition ==
                                      ProductCondition
                                          .newItem
                                  ? 'Condition: New'
                                  : 'Condition: Used',

                              style: AppTextStyles
                                  .bodySecondary
                                  .copyWith(
                                color:
                                    secondaryTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              
              
              

              Padding(
                padding: const EdgeInsets.all(16),

                child: !isMyProduct

                    
                    ? BlocBuilder<
                        ProductDetailsCubit,
                        ProductDetailsState
                      >(
                        buildWhen:
                            (previous, current) =>
                                previous
                                    .isStartingConversation !=
                                current
                                    .isStartingConversation,

                        builder: (context, state) {
                          return ChatButton(
                            isLoading:
                                state.isStartingConversation,

                            onPressed: () =>
                                _onChatPressed(context),
                          );
                        },
                      )

                    
                    : Container(
                        width: double.infinity,

                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 16,
                        ),

                        decoration: BoxDecoration(
                          color: infoBackgroundColor,

                          borderRadius:
                              BorderRadius.circular(12),

                          border: Border.all(
                            color: isDark
                                ? Colors.white24
                                : AppColors.textSecondary
                                    .withValues(
                                    alpha: 0.2,
                                  ),
                          ),
                        ),

                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.center,

                          children: [

                            Icon(
                              Icons.info_outline,
                              color: isDark
                                  ? Colors.white70
                                  : AppColors.textSecondary,
                            ),

                            const SizedBox(width: 8),

                            Flexible(
                              child: Text(
                                'This item is listed in your personal store',

                                textAlign: TextAlign.center,

                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white
                                      : AppColors
                                          .textSecondary,

                                  fontSize: 15,

                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}





class BottomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();

    path.lineTo(
      0,
      size.height - 60,
    );

    var firstControlPoint = Offset(
      size.width / 2,
      size.height + 20,
    );

    var firstEndPoint = Offset(
      size.width,
      size.height - 60,
    );

    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );

    path.lineTo(
      size.width,
      0,
    );

    path.close();

    return path;
  }

  @override
  bool shouldReclip(
    CustomClipper<Path> oldClipper,
  ) =>
      false;
}