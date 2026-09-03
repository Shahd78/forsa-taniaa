import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/styles/app_colors.dart';
import '../../core/widgets/loading_indicator.dart';

import 'cubit/chat_state.dart';
import 'cubit/conversation_list_cubit.dart';
import 'chat_screen.dart';

class ChatListScreen
    extends StatelessWidget {

  const ChatListScreen({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
  ) {

    final isDark =
        Theme.of(context)
            .brightness ==
            Brightness.dark;

    final backgroundColor =
        isDark
            ? const Color(0xFF121212)
            : Colors.white;

    final textColor =
        isDark
            ? Colors.white
            : const Color(0xFF6B3F3F);

    final secondaryTextColor =
        isDark
            ? Colors.white70
            : const Color(0xFF6B3F3F);

    final dividerColor =
        isDark
            ? Colors.white12
            : Colors.black12;

    return BlocProvider(
      create: (_) =>
          ConversationListCubit()
            ..listenToConversations(),

      child: Scaffold(
        backgroundColor:
            backgroundColor,

        
        
        

        appBar: AppBar(
          backgroundColor:
              backgroundColor,

          foregroundColor:
              textColor,

          elevation: 0,

          title: Text(
            'Chats',
            style: TextStyle(
              color: textColor,
              fontWeight:
                  FontWeight.bold,
              fontSize: 22,
            ),
          ),
        ),

        
        
        

        body: BlocBuilder<
            ConversationListCubit,
            ConversationListState>(
          builder:
              (context, state) {

            switch (state.status) {

              case ConversationListStatus.loading:
                return const LoadingIndicator();

              case ConversationListStatus.error:
                return Center(
                  child: Text(
                    'Unable to load chats',
                    style: TextStyle(
                      color:
                          secondaryTextColor,
                    ),
                  ),
                );

              case ConversationListStatus.empty:
                return Center(
                  child: Text(
                    'No chats yet',
                    style: TextStyle(
                      color:
                          secondaryTextColor,
                    ),
                  ),
                );

              case ConversationListStatus.loaded:

                final myUid =
                    FirebaseAuth
                        .instance
                        .currentUser
                        ?.uid ??
                        '';

                return ListView.separated(
                  itemCount:
                      state.conversations.length,

                  separatorBuilder:
                      (_, _) =>
                          Divider(
                    height: 1,
                    color:
                        dividerColor,
                  ),

                  itemBuilder:
                      (context, index) {

                    final conversation =
                        state.conversations[
                            index];

                    final otherUid =
                        conversation
                            .otherParticipant(
                      myUid,
                    );

                    final unread =
                        conversation
                            .unreadFor(
                      myUid,
                    );

                    return FutureBuilder<
                        DocumentSnapshot<
                            Map<String,
                                dynamic>>>(
                      future:
                          FirebaseFirestore
                              .instance
                              .collection(
                                  'users')
                              .doc(
                                otherUid,
                              )
                              .get(),

                      builder:
                          (context, snapshot) {

                        if (snapshot
                                .connectionState ==
                            ConnectionState
                                .waiting) {

                          return ListTile(
                            leading:
                                CircleAvatar(
                              radius: 26,
                              backgroundColor:
                                  AppColors
                                      .primary
                                      .withOpacity(
                                0.2,
                              ),
                            ),

                            title:
                                Container(
                              width: 100,
                              height: 14,
                              color: isDark
                                  ? Colors
                                      .white12
                                  : Colors
                                      .black12,
                            ),
                          );
                        }

                        final userData =
                            snapshot.data
                                ?.data();

                        final name =
                            userData?[
                                    'name'] ??
                                'User';

                        final photoUrl =
                            userData?[
                                    'photoUrl'] ??
                                '';

                        
                        
                        

                        return ListTile(
                          contentPadding:
                              const EdgeInsets
                                  .symmetric(
                            horizontal: 18,
                            vertical: 7,
                          ),

                          
                          
                          

                          leading:
                              CircleAvatar(
                            radius: 27,

                            backgroundColor:
                                AppColors
                                    .primary,

                            backgroundImage:
                                photoUrl
                                        .toString()
                                        .isNotEmpty
                                    ? NetworkImage(
                                        photoUrl
                                            .toString(),
                                      )
                                    : null,

                            child: photoUrl
                                    .toString()
                                    .isEmpty
                                ? Text(
                                    name
                                            .toString()
                                            .isNotEmpty
                                        ? name
                                            .toString()[0]
                                            .toUpperCase()
                                        : 'U',

                                    style:
                                        const TextStyle(
                                      color:
                                          Colors.white,
                                      fontSize:
                                          20,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),

                          
                          
                          

                          title: Row(
                            children: [

                              Expanded(
                                child: Text(
                                  name.toString(),

                                  style:
                                      TextStyle(
                                    color:
                                        textColor,
                                    fontWeight:
                                        unread > 0
                                            ? FontWeight
                                                .bold
                                            : FontWeight
                                                .w500,
                                    fontSize:
                                        16,
                                  ),
                                ),
                              ),

                              if (unread > 0)
                                Container(
                                  constraints:
                                      const BoxConstraints(
                                    minWidth:
                                        22,
                                    minHeight:
                                        22,
                                  ),

                                  padding:
                                      const EdgeInsets
                                          .symmetric(
                                    horizontal:
                                        5,
                                  ),

                                  decoration:
                                      BoxDecoration(
                                    color:
                                        AppColors
                                            .primary,
                                    shape:
                                        BoxShape
                                            .circle,
                                  ),

                                  child:
                                      Center(
                                    child: Text(
                                      unread > 99
                                          ? '99+'
                                          : unread
                                              .toString(),

                                      style:
                                          const TextStyle(
                                        color:
                                            Colors.white,
                                        fontSize:
                                            10,
                                        fontWeight:
                                            FontWeight
                                                .bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          
                          
                          

                          subtitle:
                              Text(
                            conversation
                                    .lastMessage
                                    .isEmpty
                                ? 'Start conversation'
                                : conversation
                                    .lastMessage,

                            maxLines: 1,

                            overflow:
                                TextOverflow
                                    .ellipsis,

                            style:
                                TextStyle(
                              color:
                                  unread > 0
                                      ? textColor
                                      : secondaryTextColor,
                              fontSize:
                                  14,
                              fontWeight:
                                  unread > 0
                                      ? FontWeight
                                          .w600
                                      : FontWeight
                                          .normal,
                            ),
                          ),

                          onTap: () {

                            Navigator.of(
                              context,
                            ).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ChatScreen(
                                  conversationId:
                                      conversation
                                          .id,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                );
            }
          },
        ),
      ),
    );
  }
}