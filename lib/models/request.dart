import 'package:uuid/uuid.dart';

enum RequestStatus { pending, confirmed, partiallyFulfilled }

class RequestItem {
  final String id;
  final String name;
  final String description;
  final int quantity;
  bool? isAvailable;

  RequestItem({
    String? id,
    required this.name,
    required this.description,
    required this.quantity,
    this.isAvailable,
  }) : id = id ?? const Uuid().v4();

  factory RequestItem.fromJson(Map<String, dynamic> json) {
    return RequestItem(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      quantity: json['quantity'],
      isAvailable: json['isAvailable'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'quantity': quantity,
      'isAvailable': isAvailable,
    };
  }

  RequestItem copyWith({
    String? id,
    String? name,
    String? description,
    int? quantity,
    bool? isAvailable,
  }) {
    return RequestItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}

class Request {
  final String id;
  final String userId;
  final String userName;
  final List<RequestItem> items;
  final RequestStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? lastReminderAt;

  const Request({
    required this.id,
    required this.userId,
    required this.userName,
    required this.items,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.lastReminderAt,
  });

  factory Request.fromJson(Map<String, dynamic> json) {
    return Request(
      id: json['id'],
      userId: json['userId'],
      userName: json['userName'],
      items: (json['items'] as List)
          .map((item) => RequestItem.fromJson(item))
          .toList(),
      status: RequestStatus.values.firstWhere(
        (status) => status.toString().split('.').last == json['status'],
      ),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt:
          json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      lastReminderAt: json['lastReminderAt'] != null
          ? DateTime.parse(json['lastReminderAt'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'items': items.map((item) => item.toJson()).toList(),
      'status': status.toString().split('.').last,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'lastReminderAt': lastReminderAt?.toIso8601String(),
    };
  }

  Request copyWith({
    String? id,
    String? userId,
    String? userName,
    List<RequestItem>? items,
    RequestStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastReminderAt,
  }) {
    return Request(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      items: items ?? this.items,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastReminderAt: lastReminderAt ?? this.lastReminderAt,
    );
  }
}
