import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:flutter_application_1/features/chat/chat_list_screen.dart';
import 'package:flutter_application_1/features/chat/cubit/conversation_list_cubit.dart';
import 'package:flutter_application_1/features/chat/cubit/chat_state.dart';
import '../../core/styles/app_colors.dart';
import '../../core/styles/app_text_styles.dart';
import '../../core/widgets/loading_indicator.dart';
import '../../core/theme/theme_cubit.dart';

import '../product_details/product_details_screen.dart';
import 'cubit/home_cubit.dart';
import 'cubit/home_state.dart';
import 'widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  
  
  

  final TextEditingController _searchController =
      TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  
  
  

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim().toLowerCase();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        

        BlocProvider<HomeCubit>(
          create: (_) => HomeCubit()..listenToFeed(),
        ),

        
        

        BlocProvider<ConversationListCubit>(
          create: (_) =>
              ConversationListCubit()..listenToConversations(),
        ),
      ],

      child: Scaffold(
        body: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            final isDark = themeMode == ThemeMode.dark;

            final backgroundColor = isDark
                ? const Color(0xFF121212)
                : Colors.white;

            final textColor = isDark
                ? Colors.white
                : const Color(0xFF6B3F3F);

            final searchColor = isDark
                ? const Color(0xFF242424)
                : const Color(0xFFF5F5F5);

            final secondaryColor = isDark
                ? Colors.white70
                : AppColors.bubbleMine;

            return Container(
              color: backgroundColor,

              child: SafeArea(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    
                    
                    

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),

                      child: Row(
                        children: [

                          

                          Expanded(
                            child: Text(
                              'Welcome!',

                              style: TextStyle(
                                fontSize: 28,
                                fontWeight:
                                    FontWeight.bold,
                                color: textColor,
                                fontFamily:
                                    'PlayfairDisplay',
                              ),
                            ),
                          ),

                          

                          IconButton(
                            icon: Icon(
                              isDark
                                  ? Icons.light_mode
                                  : Icons.dark_mode_outlined,
                              color: textColor,
                            ),

                            onPressed: () {
                              context
                                  .read<ThemeCubit>()
                                  .toggleTheme(!isDark);
                            },
                          ),

                          
                          
                          

                          BlocBuilder<
                              ConversationListCubit,
                              ConversationListState>(
                            builder: (context, state) {

                              final myUid =
                                  FirebaseAuth
                                      .instance
                                      .currentUser
                                      ?.uid ??
                                  '';

                              

                              int totalUnread = 0;

                              for (final conversation
                                  in state.conversations) {
                                totalUnread +=
                                    conversation
                                        .unreadFor(myUid);
                              }

                              return Stack(
                                clipBehavior: Clip.none,

                                children: [

                                  

                                  IconButton(
                                    icon: Icon(
                                      Icons
                                          .chat_bubble_outline,
                                      color:
                                          textColor,
                                    ),

                                    onPressed: () {
                                      Navigator.of(
                                              context)
                                          .push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const ChatListScreen(),
                                        ),
                                      );
                                    },
                                  ),

                                  

                                  if (totalUnread > 0)
                                    Positioned(
                                      right: 2,
                                      top: 2,

                                      child: Container(
                                        constraints:
                                            const BoxConstraints(
                                          minWidth: 18,
                                          minHeight: 18,
                                        ),

                                        padding:
                                            const EdgeInsets
                                                .symmetric(
                                          horizontal: 4,
                                        ),

                                        decoration:
                                            BoxDecoration(
                                          color:
                                              AppColors
                                                  .primary,

                                          shape:
                                              BoxShape.circle,

                                          border:
                                              Border.all(
                                            color:
                                                backgroundColor,
                                            width: 2,
                                          ),
                                        ),

                                        child: Center(
                                          child: Text(
                                            totalUnread > 99
                                                ? '99+'
                                                : totalUnread
                                                    .toString(),

                                            style:
                                                const TextStyle(
                                              color:
                                                  Colors.white,
                                              fontSize: 9,
                                              fontWeight:
                                                  FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),





Padding(
  padding: const EdgeInsets.symmetric(
    horizontal: 20,
  ),
  child: TextField(
    controller: _searchController,

    onChanged: _onSearchChanged,

    style: TextStyle(
      color: Colors.white,
      fontSize: 14,
    ),

    decoration: InputDecoration(
      hintText: 'Search',

      hintStyle: TextStyle(
        color: Colors.white,
      ),

      
      prefixIcon: Icon(
        Icons.search,
        color: Colors.white,
        size: 22,
      ),

      
      suffixIcon: _searchQuery.isNotEmpty
          ? GestureDetector(
              onTap: () {
                _searchController.clear();
                _onSearchChanged('');
              },
              child: Icon(
                Icons.close,
                color: Colors.white,
                size: 20,
              ),
            )
          : null,

      
      filled: true,
      fillColor:  isDark? AppColors.primary.withOpacity(0.1):secondaryColor,

      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),

      
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color:isDark? const Color.fromARGB(255, 157, 120, 10):Colors.amber,
          width: 1,
        ),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:  BorderSide(
          color:isDark?  Color.fromARGB(255, 157, 120, 10):Colors.amber,
          width: 1,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:  BorderSide(
        color:isDark?  Color.fromARGB(255, 157, 120, 10):Colors.amber,
          width: 1.5,
        ),
      ),
    ),
  ),
),

const SizedBox(height: 16),

                    
                    
                    

                    Expanded(
                      child: BlocBuilder<
                          HomeCubit,
                          HomeState>(
                        builder:
                            (context, state) {

                          

                          if (state.status ==
                              HomeStatus.loading) {
                            return const LoadingIndicator();
                          }

                          

                          if (state.status ==
                              HomeStatus.error) {
                            return Center(
                              child: Text(
                                state.errorMessage ??
                                    'Something went wrong',

                                style: TextStyle(
                                  color: textColor,
                                ),
                              ),
                            );
                          }

                          
                          
                          

                          final filteredProducts =
                              state.products
                                  .where((product) {

                            if (_searchQuery
                                .isEmpty) {
                              return true;
                            }

                            return product.title
                                .toLowerCase()
                                .contains(
                                  _searchQuery,
                                );
                          }).toList();

                          

                          if (filteredProducts.isEmpty) {
                            return _SearchEmpty(
                              searchQuery:
                                  _searchQuery,
                              isDark: isDark,
                            );
                          }

                          

                          return GridView.builder(
                            padding:
                                const EdgeInsets
                                    .symmetric(
                              horizontal: 16,
                            ),

                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 0.68,
                            ),

                            itemCount:
                                filteredProducts.length,

                            itemBuilder:
                                (context, index) {

                              final product =
                                  filteredProducts[
                                      index];

                              return ProductCard(
                                product: product,

                                onTap: () {
                                  Navigator.of(
                                          context)
                                      .push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ProductDetailsScreen(
                                        product:
                                            product,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}





class _SearchEmpty extends StatelessWidget {
  final String searchQuery;
  final bool isDark;

  const _SearchEmpty({
    required this.searchQuery,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark
        ? Colors.white
        : const Color(0xFF6B3F3F);

    return Center(
      child: Padding(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 32,
        ),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [

            Icon(
              Icons.search_off,
              size: 70,
              color: AppColors.primary,
            ),

            const SizedBox(height: 20),

            Text(
              'No products found',

              style:
                  AppTextStyles.heading2.copyWith(
                color: textColor,
              ),

              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              'No products match "$searchQuery"',

              style:
                  AppTextStyles.bodySecondary.copyWith(
                color: isDark
                    ? Colors.white70
                    : const Color(0xFF6B3F3F),
              ),

              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}



class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed();

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    final textColor = isDark
        ? Colors.white
        : const Color(0xFF6B3F3F);

    return Center(
      child: Padding(
        padding:
            const EdgeInsets.symmetric(
          horizontal: 32,
        ),

        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,

          children: [

            Icon(
              Icons.checkroom_outlined,
              size: 80,
              color: AppColors.primary,
            ),

            const SizedBox(height: 24),

            Text(
              'Welcome to Second Chance!',

              style:
                  AppTextStyles.heading2.copyWith(
                color: textColor,
              ),

              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            Text(
              'Add your first item now',

              style:
                  AppTextStyles.bodySecondary.copyWith(
                color: isDark
                    ? Colors.white70
                    : const Color(0xFF6B3F3F),
              ),

              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}