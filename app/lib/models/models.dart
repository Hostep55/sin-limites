/// Data models for Sin Límites app

class Venue {
  final String id;
  final String name;

  Venue({required this.id, required this.name});

  factory Venue.fromJson(Map<String, dynamic> json) {
    return Venue(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
    );
  }
}

class Table {
  final String id;
  final String venueId;
  final int number;
  final bool isActive;
  final String tableSecret;
  final List<int> blockedBy;

  Table({
    required this.id,
    required this.venueId,
    required this.number,
    required this.isActive,
    required this.tableSecret,
    this.blockedBy = const [],
  });

  factory Table.fromJson(Map<String, dynamic> json) {
    return Table(
      id: json['id'] ?? '',
      venueId: json['venueId'] ?? '',
      number: json['number'] ?? 0,
      isActive: json['isActive'] ?? true,
      tableSecret: json['tableSecret'] ?? '',
      blockedBy: json['blockedBy'] != null 
          ? List<int>.from(json['blockedBy']) 
          : [],
    );
  }
}

class MenuItem {
  final String id;
  final String venueId;
  final String name;
  final String description;
  final int price;
  final List<String> tags;
  final String category;
  final bool alcoholic;
  final bool inStock;

  MenuItem({
    required this.id,
    required this.venueId,
    required this.name,
    required this.description,
    required this.price,
    required this.tags,
    required this.category,
    required this.alcoholic,
    required this.inStock,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] ?? '',
      venueId: json['venueId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: json['price'] ?? 0,
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
      category: json['category'] ?? '',
      alcoholic: json['alcoholic'] ?? false,
      inStock: json['inStock'] ?? true,
    );
  }

  String get formattedPrice {
    return '\$${price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    )}';
  }
}

class TableSession {
  final String id;
  final String venueId;
  final int tableNumber;
  final DateTime startedAt;
  final DateTime? endedAt;
  final List<String> preferencesTags;
  final String sessionToken;
  final bool isActive;

  TableSession({
    required this.id,
    required this.venueId,
    required this.tableNumber,
    required this.startedAt,
    this.endedAt,
    required this.preferencesTags,
    required this.sessionToken,
    required this.isActive,
  });

  factory TableSession.fromJson(Map<String, dynamic> json) {
    return TableSession(
      id: json['id'] ?? '',
      venueId: json['venueId'] ?? '',
      tableNumber: json['tableNumber'] ?? 0,
      startedAt: DateTime.parse(json['startedAt']),
      endedAt: json['endedAt'] != null ? DateTime.parse(json['endedAt']) : null,
      preferencesTags: json['preferencesTags'] != null 
          ? List<String>.from(json['preferencesTags']) 
          : [],
      sessionToken: json['sessionToken'] ?? '',
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'venueId': venueId,
      'tableNumber': tableNumber,
      'startedAt': startedAt.toIso8601String(),
      'endedAt': endedAt?.toIso8601String(),
      'preferencesTags': preferencesTags,
      'sessionToken': sessionToken,
      'isActive': isActive,
    };
  }
}

class ContactAttempt {
  final String id;
  final String venueId;
  final int fromTableNumber;
  final int toTableNumber;
  final List<OrderItem> items;
  final bool isSecond;
  final String? secondMessage;
  final String status; // PENDING, DELIVERED
  final DateTime createdAt;
  final DateTime? deliveredAt;

  ContactAttempt({
    required this.id,
    required this.venueId,
    required this.fromTableNumber,
    required this.toTableNumber,
    required this.items,
    required this.isSecond,
    this.secondMessage,
    required this.status,
    required this.createdAt,
    this.deliveredAt,
  });

  factory ContactAttempt.fromJson(Map<String, dynamic> json) {
    return ContactAttempt(
      id: json['id'] ?? '',
      venueId: json['venueId'] ?? '',
      fromTableNumber: json['fromTableNumber'] ?? 0,
      toTableNumber: json['toTableNumber'] ?? 0,
      items: json['items'] != null
          ? (json['items'] as List).map((i) => OrderItem.fromJson(i)).toList()
          : [],
      isSecond: json['isSecond'] ?? false,
      secondMessage: json['secondMessage'],
      status: json['status'] ?? 'PENDING',
      createdAt: DateTime.parse(json['created']),
      deliveredAt: json['deliveredAt'] != null 
          ? DateTime.parse(json['deliveredAt']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'venueId': venueId,
      'fromTableNumber': fromTableNumber,
      'toTableNumber': toTableNumber,
      'items': items.map((i) => i.toJson()).toList(),
      'isSecond': isSecond,
      'secondMessage': secondMessage,
      'status': status,
      'deliveredAt': deliveredAt?.toIso8601String(),
    };
  }

  int get totalPrice {
    return items.fold(0, (sum, item) => sum + (item.priceSnapshot * item.qty));
  }
}

class OrderItem {
  final String menuItemId;
  final int qty;
  final int priceSnapshot;

  OrderItem({
    required this.menuItemId,
    required this.qty,
    required this.priceSnapshot,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      menuItemId: json['menuItemId'] ?? '',
      qty: json['qty'] ?? 1,
      priceSnapshot: json['priceSnapshot'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'menuItemId': menuItemId,
      'qty': qty,
      'priceSnapshot': priceSnapshot,
    };
  }
}

class ChatRoom {
  final String id;
  final String venueId;
  final int fromTableNumber;
  final int toTableNumber;
  final String status; // OPEN, DECLINED, CLOSED
  final DateTime createdAt;

  ChatRoom({
    required this.id,
    required this.venueId,
    required this.fromTableNumber,
    required this.toTableNumber,
    required this.status,
    required this.createdAt,
  });

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    return ChatRoom(
      id: json['id'] ?? '',
      venueId: json['venueId'] ?? '',
      fromTableNumber: json['fromTableNumber'] ?? 0,
      toTableNumber: json['toTableNumber'] ?? 0,
      status: json['status'] ?? 'OPEN',
      createdAt: DateTime.parse(json['created']),
    );
  }
}

class ChatMessage {
  final String id;
  final String roomId;
  final int senderTableNumber;
  final String text;
  final DateTime createdAt;

  ChatMessage({
    required this.id,
    required this.roomId,
    required this.senderTableNumber,
    required this.text,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? '',
      roomId: json['roomId'] ?? '',
      senderTableNumber: json['senderTableNumber'] ?? 0,
      text: json['text'] ?? '',
      createdAt: DateTime.parse(json['created']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomId': roomId,
      'senderTableNumber': senderTableNumber,
      'text': text,
    };
  }
}
