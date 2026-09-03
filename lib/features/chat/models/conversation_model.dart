class ConversationModel {
  final String id;
  final List<String> participants;

  final String lastMessage;
  final DateTime lastMessageAt;

  final int unreadForSeller;
  final int unreadForBuyer;

  const ConversationModel({
    required this.id,
    required this.participants,
    required this.lastMessage,
    required this.lastMessageAt,
    this.unreadForSeller = 0,
    this.unreadForBuyer = 0,
  });

  factory ConversationModel.fromMap(
    Map<String, dynamic> map,
    String id,
  ) {
    return ConversationModel(
      id: id,

      participants:
          List<String>.from(map['participants'] ?? []),

      lastMessage:
          map['lastMessage'] ?? '',

      lastMessageAt:
          map['lastMessageAt'] != null
              ? DateTime.tryParse(
                    map['lastMessageAt'].toString(),
                  ) ??
                  DateTime.now()
              : DateTime.now(),

      unreadForSeller:
          (map['unreadForSeller'] ?? 0) as int,

      unreadForBuyer:
          (map['unreadForBuyer'] ?? 0) as int,
    );
  }

  String otherParticipant(String myUid) {
    return participants.firstWhere(
      (p) => p != myUid,
      orElse: () => '',
    );
  }

  int unreadFor(String myUid) {
    if (participants.isEmpty) return 0;

    
    

    if (participants.length > 1 &&
        participants[1] == myUid) {
      return unreadForSeller;
    }

    return unreadForBuyer;
  }
}