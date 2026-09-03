import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/styles/app_colors.dart';
import '../../core/widgets/loading_indicator.dart';
import '../home/models/product_model.dart';
import 'cubit/chat_state.dart';
import 'cubit/chat_thread_cubit.dart';
import 'widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;
  final ProductModel? product;

  const ChatScreen({
    super.key,
    required this.conversationId,
    this.product,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  int _lastMessageCount = 0;

  bool _suggestedMessageVisible = true;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  
  
  

  void _scrollToBottom() {
    if (!_scrollController.hasClients) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  
  
  

  Future<void> _handleSend(BuildContext context) async {
    final text = _messageController.text;

    if (text.trim().isEmpty) {
      return;
    }

    _messageController.clear();

    final success =
        await context.read<ChatThreadCubit>().sendMessage(text);

    if (!success && mounted) {
      _messageController.text = text;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Message failed to send. Please try again.',
          ),
        ),
      );
    }
  }

  
  
  

  Future<void> _sendSuggestedMessage(
    BuildContext context,
  ) async {
    final product = widget.product;

    if (product == null) {
      return;
    }

    final message =
        'Hi, is ${product.title} available for '
        '${product.price.toStringAsFixed(0)} EGP?';

    
    setState(() {
      _suggestedMessageVisible = false;
    });

    final success =
        await context.read<ChatThreadCubit>().sendMessage(message);

    
    if (!success && mounted) {
      setState(() {
        _suggestedMessageVisible = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Message failed to send. Please try again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark ? const Color(0xFF121212) : Colors.white;

    final textColor =
        isDark ? Colors.white : const Color(0xFF6B3F3F);

    final inputColor =
        isDark ? const Color(0xFF242424) : const Color(0xFFF5F5F5);

    final hintColor =
        isDark ? Colors.white54 : const Color(0xFF8A6A6A);

    final myUid =
        FirebaseAuth.instance.currentUser?.uid ?? '';

    
    
    
    
    
    

    return BlocProvider(
      create: (_) => ChatThreadCubit(
        conversationId: widget.conversationId,
      )
        ..listenToMessages()
        ..markMessagesAsRead(),

      child: Builder(
        builder: (context) {
          return Scaffold(
            backgroundColor: backgroundColor,

            
            
            

            appBar: AppBar(
              backgroundColor: backgroundColor,
              foregroundColor: textColor,
              elevation: 0,

              title: Text(
                'Chat',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            
            
            

            body: Column(
              children: [

                
                
                

                Expanded(
                  child: BlocConsumer<
                      ChatThreadCubit,
                      ChatThreadState>(
                    listener: (context, state) {
                      if (state.messages.length !=
                          _lastMessageCount) {
                        _lastMessageCount =
                            state.messages.length;

                        _scrollToBottom();
                      }
                    },

                    builder: (context, state) {

                      

                      if (state.status ==
                          ChatThreadStatus.loading) {
                        return const LoadingIndicator();
                      }

                      

                      if (state.status ==
                          ChatThreadStatus.error) {
                        return Center(
                          child: Text(
                            'Unable to load messages',
                            style: TextStyle(
                              color: textColor,
                            ),
                          ),
                        );
                      }

                      

                      if (state.messages.isEmpty) {
                        return Center(
                          child: Text(
                            'Start a conversation',
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white70
                                  : const Color(0xFF6B3F3F),
                            ),
                          ),
                        );
                      }

                      

                      return ListView.builder(
                        controller: _scrollController,

                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),

                        itemCount: state.messages.length,

                        itemBuilder: (context, index) {
                          final message =
                              state.messages[index];

                          return MessageBubble(
                            text: message.text,

                            isMine:
                                message.senderId == myUid,
                          );
                        },
                      );
                    },
                  ),
                ),

                
                
                

                if (widget.product != null &&
                    _suggestedMessageVisible)

                  _SuggestedMessage(
                    productTitle:
                        widget.product!.title,

                    productPrice:
                        widget.product!.price,

                    onTap: () {
                      
                      
                      

                      _sendSuggestedMessage(context);
                    },
                  ),

                
                
                

                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      12,
                      8,
                      12,
                      10,
                    ),

                    child: Row(
                      children: [

                        

                        Expanded(
                          child: TextField(
                            controller:
                                _messageController,

                            style: TextStyle(
                              color: textColor,
                            ),

                            decoration:
                                InputDecoration(
                              hintText: 'Message',

                              hintStyle:
                                  TextStyle(
                                color: hintColor,
                              ),

                              filled: true,

                              fillColor:
                                  inputColor,

                              border:
                                  OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(
                                  25,
                                ),
                                borderSide:
                                    BorderSide.none,
                              ),

                              enabledBorder:
                                  OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(
                                  25,
                                ),
                                borderSide:
                                    BorderSide.none,
                              ),

                              focusedBorder:
                                  OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.circular(
                                  25,
                                ),
                                borderSide:
                                    BorderSide(
                                  color:
                                      AppColors.primary,
                                ),
                              ),

                              contentPadding:
                                  const EdgeInsets
                                      .symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        

                        BlocBuilder<
                            ChatThreadCubit,
                            ChatThreadState>(
                          buildWhen:
                              (previous, current) =>
                                  previous.isSending !=
                                  current.isSending,

                          builder:
                              (context, state) {
                            return CircleAvatar(
                              radius: 22,

                              backgroundColor:
                                  AppColors.primary,

                              child: IconButton(
                                onPressed:
                                    state.isSending
                                        ? null
                                        : () =>
                                            _handleSend(
                                              context,
                                            ),

                                icon:
                                    state.isSending
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child:
                                                CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color:
                                                  Colors.white,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.send,
                                            color:
                                                Colors.white,
                                            size: 19,
                                          ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}




class _SuggestedMessage extends StatelessWidget {
  final String productTitle;
  final double productPrice;
  final VoidCallback onTap;

  const _SuggestedMessage({
    required this.productTitle,
    required this.productPrice,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    final backgroundColor =
        isDark
            ? const Color(0xFF2A2A2A)
            : const Color(0xFFF1E8E8);

    final textColor =
        isDark
            ? Colors.white
            : const Color(0xFF6B3F3F);

    return Center(
      child: GestureDetector(
        onTap: onTap,

        child: Container(
          margin: const EdgeInsets.only(
            left: 40,
            right: 40,
            bottom: 4,
          ),

          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 7,
          ),

          decoration: BoxDecoration(
            color: backgroundColor,

            borderRadius:
                BorderRadius.circular(14),

            border: Border.all(
              color:
                  AppColors.primary.withOpacity(0.3),
            ),
          ),

          child: Row(
            mainAxisSize: MainAxisSize.min,

            children: [

              Icon(
                Icons.chat_bubble_outline,
                size: 15,
                color: AppColors.primary,
              ),

              const SizedBox(width: 5),

              Flexible(
                child: Text(
                  'Hi, is $productTitle available for '
                  '${productPrice.toStringAsFixed(0)} EGP?',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: textColor,
                    fontSize: 12,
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