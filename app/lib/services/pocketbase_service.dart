import 'package:flutter/foundation.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:sin_limites/models/models.dart';

/// Service for interacting with PocketBase backend
class PocketBaseService extends ChangeNotifier {
  late PocketBase _pb;
  String? _baseUrl;
  bool _isConnected = false;

  PocketBase get pb => _pb;
  bool get isConnected => _isConnected;
  String? get baseUrl => _baseUrl;

  PocketBaseService() {
    // Default to localhost for dev
    _baseUrl = 'http://192.168.1.100:8090'; // Change to your LAN IP
    _pb = PocketBase(_baseUrl!);
  }

  /// Initialize connection with custom base URL
  void initialize(String baseUrl) {
    _baseUrl = baseUrl;
    _pb = PocketBase(baseUrl);
    _isConnected = true;
    notifyListeners();
  }

  /// Verify QR code and create/get table session
  Future<TableSession> verifyQRAndCreateSession(
    String venueId,
    int tableNumber,
    String tableSecret,
  ) async {
    try {
      // Verify table exists and secret matches
      final tables = await _pb.collection('tables').getFullList(
        filter: 'venueId = "$venueId" && number = $tableNumber && tableSecret = "$tableSecret"',
      );

      if (tables.isEmpty) {
        throw Exception('Mesa inválida o código QR incorrecto');
      }

      final table = tables.first;
      if (!table.data['isActive']) {
        throw Exception('Esta mesa no está activa');
      }

      // Generate session token
      final sessionToken = _generateSessionToken();

      // Check if active session exists
      final existingSessions = await _pb.collection('table_sessions').getFullList(
        filter: 'venueId = "$venueId" && tableNumber = $tableNumber && isActive = true',
      );

      TableSession session;
      if (existingSessions.isNotEmpty) {
        // Return existing session
        session = TableSession.fromJson(existingSessions.first.toJson());
      } else {
        // Create new session
        final record = await _pb.collection('table_sessions').create(
          body: {
            'venueId': venueId,
            'tableNumber': tableNumber,
            'startedAt': DateTime.now().toIso8601String(),
            'sessionToken': sessionToken,
            'isActive': true,
            'preferencesTags': [],
          },
        );
        session = TableSession.fromJson(record.toJson());
      }

      return session;
    } catch (e) {
      throw Exception('Error al verificar mesa: $e');
    }
  }

  /// Update table preferences
  Future<void> updatePreferences(String sessionId, List<String> tags) async {
    try {
      await _pb.collection('table_sessions').update(
        sessionId,
        body: {'preferencesTags': tags},
      );
    } catch (e) {
      throw Exception('Error al guardar preferencias: $e');
    }
  }

  /// Get all active tables for a venue
  Future<List<Table>> getActiveTables(String venueId) async {
    try {
      final records = await _pb.collection('tables').getFullList(
        filter: 'venueId = "$venueId" && isActive = true',
        sort: 'number',
      );
      return records.map((r) => Table.fromJson(r.toJson())).toList();
    } catch (e) {
      throw Exception('Error al cargar mesas: $e');
    }
  }

  /// Get table session by table number
  Future<TableSession?> getTableSession(String venueId, int tableNumber) async {
    try {
      final records = await _pb.collection('table_sessions').getFullList(
        filter: 'venueId = "$venueId" && tableNumber = $tableNumber && isActive = true',
      );
      if (records.isEmpty) return null;
      return TableSession.fromJson(records.first.toJson());
    } catch (e) {
      return null;
    }
  }

  /// Get menu items for a venue
  Future<List<MenuItem>> getMenuItems(String venueId) async {
    try {
      final records = await _pb.collection('menu_items').getFullList(
        filter: 'venueId = "$venueId"',
        sort: 'category,name',
      );
      return records.map((r) => MenuItem.fromJson(r.toJson())).toList();
    } catch (e) {
      throw Exception('Error al cargar menú: $e');
    }
  }

  /// Create contact attempt (send order)
  Future<ContactAttempt> createContactAttempt({
    required String venueId,
    required int fromTableNumber,
    required int toTableNumber,
    required List<OrderItem> items,
    required bool isSecond,
    String? message,
  }) async {
    try {
      final record = await _pb.collection('contact_attempts').create(
        body: {
          'venueId': venueId,
          'fromTableNumber': fromTableNumber,
          'toTableNumber': toTableNumber,
          'items': items.map((i) => i.toJson()).toList(),
          'isSecond': isSecond,
          'secondMessage': message,
          'status': 'PENDING',
        },
      );
      return ContactAttempt.fromJson(record.toJson());
    } catch (e) {
      throw Exception('Error al enviar pedido: $e');
    }
  }

  /// Get contact attempts for a table
  Future<List<ContactAttempt>> getContactAttempts({
    required String venueId,
    int? fromTable,
    int? toTable,
  }) async {
    try {
      String filter = 'venueId = "$venueId"';
      if (fromTable != null) {
        filter += ' && fromTableNumber = $fromTable';
      }
      if (toTable != null) {
        filter += ' && toTableNumber = $toTable';
      }

      final records = await _pb.collection('contact_attempts').getFullList(
        filter: filter,
        sort: '-created',
      );
      return records.map((r) => ContactAttempt.fromJson(r.toJson())).toList();
    } catch (e) {
      throw Exception('Error al cargar pedidos: $e');
    }
  }

  /// Mark order as delivered (staff only)
  Future<void> markOrderDelivered(String orderId) async {
    try {
      await _pb.collection('contact_attempts').update(
        orderId,
        body: {
          'status': 'DELIVERED',
          'deliveredAt': DateTime.now().toIso8601String(),
        },
      );
    } catch (e) {
      throw Exception('Error al marcar como entregado: $e');
    }
  }

  /// Create chat room
  Future<ChatRoom> createChatRoom({
    required String venueId,
    required int fromTableNumber,
    required int toTableNumber,
  }) async {
    try {
      final record = await _pb.collection('chat_rooms').create(
        body: {
          'venueId': venueId,
          'fromTableNumber': fromTableNumber,
          'toTableNumber': toTableNumber,
          'status': 'OPEN',
        },
      );
      return ChatRoom.fromJson(record.toJson());
    } catch (e) {
      throw Exception('Error al crear chat: $e');
    }
  }

  /// Update chat room status
  Future<void> updateChatRoomStatus(String roomId, String status) async {
    try {
      await _pb.collection('chat_rooms').update(
        roomId,
        body: {'status': status},
      );
    } catch (e) {
      throw Exception('Error al actualizar chat: $e');
    }
  }

  /// Send chat message
  Future<ChatMessage> sendChatMessage({
    required String roomId,
    required int senderTableNumber,
    required String text,
  }) async {
    try {
      final record = await _pb.collection('chat_messages').create(
        body: {
          'roomId': roomId,
          'senderTableNumber': senderTableNumber,
          'text': text,
        },
      );
      return ChatMessage.fromJson(record.toJson());
    } catch (e) {
      throw Exception('Error al enviar mensaje: $e');
    }
  }

  /// Get chat messages
  Future<List<ChatMessage>> getChatMessages(String roomId) async {
    try {
      final records = await _pb.collection('chat_messages').getFullList(
        filter: 'roomId = "$roomId"',
        sort: 'created',
      );
      return records.map((r) => ChatMessage.fromJson(r.toJson())).toList();
    } catch (e) {
      throw Exception('Error al cargar mensajes: $e');
    }
  }

  /// Verify staff PIN
  Future<bool> verifyStaffPin(String pin) async {
    try {
      final pinHash = _hashPin(pin);
      final records = await _pb.collection('staff_pins').getFullList(
        filter: 'pinHash = "$pinHash" && enabled = true',
      );
      return records.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Reset event (staff only)
  Future<void> resetEvent(String venueId) async {
    try {
      // Delete all sessions
      final sessions = await _pb.collection('table_sessions').getFullList(
        filter: 'venueId = "$venueId"',
      );
      for (var session in sessions) {
        await _pb.collection('table_sessions').delete(session.id);
      }

      // Delete all contact attempts
      final contacts = await _pb.collection('contact_attempts').getFullList(
        filter: 'venueId = "$venueId"',
      );
      for (var contact in contacts) {
        await _pb.collection('contact_attempts').delete(contact.id);
      }

      // Delete all chat rooms and messages
      final rooms = await _pb.collection('chat_rooms').getFullList(
        filter: 'venueId = "$venueId"',
      );
      for (var room in rooms) {
        final messages = await _pb.collection('chat_messages').getFullList(
          filter: 'roomId = "${room.id}"',
        );
        for (var message in messages) {
          await _pb.collection('chat_messages').delete(message.id);
        }
        await _pb.collection('chat_rooms').delete(room.id);
      }

      // Reset blocked tables
      final tables = await _pb.collection('tables').getFullList(
        filter: 'venueId = "$venueId"',
      );
      for (var table in tables) {
        await _pb.collection('tables').update(
          table.id,
          body: {'blockedBy': []},
        );
      }
    } catch (e) {
      throw Exception('Error al resetear evento: $e');
    }
  }

  String _generateSessionToken() {
    return DateTime.now().millisecondsSinceEpoch.toString() +
        '_' +
        (DateTime.now().microsecond % 10000).toString();
  }

  String _hashPin(String pin) {
    // Simple hash - in production use crypto package
    return pin; // TODO: Implement proper hashing
  }
}
