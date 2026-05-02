class Message {
  final int id;
  final int senderId;
  final int receiverId;
  final String content;
  final String? imageUrl;
  final DateTime sentAt;
  final bool isRead;

  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.content,
    this.imageUrl,
    required this.sentAt,
    this.isRead = false,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: int.tryParse(json['id'].toString()) ?? 0,
      senderId: int.tryParse(json['sender_id'].toString()) ?? 0,
      receiverId: int.tryParse(json['receiver_id'].toString()) ?? 0,
      content: json['message'] ?? '',
      imageUrl: json['image_url'],
      sentAt: DateTime.tryParse(json['sent_at'] ?? '') ?? DateTime.now(),
      isRead:
          json['is_read'] == '1' ||
          json['is_read'] == 1 ||
          json['is_read'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'sender_id': senderId,
    'receiver_id': receiverId,
    'message': content,
    'image_url': imageUrl,
    'sent_at': sentAt.toIso8601String(),
    'is_read': isRead,
  };
}
