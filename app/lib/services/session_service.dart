import 'package:flutter/foundation.dart';
import 'package:sin_limites/models/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing current table session state
class SessionService extends ChangeNotifier {
  TableSession? _currentSession;
  Venue? _currentVenue;
  bool _isStaffMode = false;

  TableSession? get currentSession => _currentSession;
  Venue? get currentVenue => _currentVenue;
  bool get isStaffMode => _isStaffMode;
  bool get hasActiveSession => _currentSession != null;
  int? get currentTableNumber => _currentSession?.tableNumber;

  /// Set current session
  void setSession(TableSession session, Venue venue) {
    _currentSession = session;
    _currentVenue = venue;
    _saveSession();
    notifyListeners();
  }

  /// Update session preferences
  void updatePreferences(List<String> tags) {
    if (_currentSession != null) {
      _currentSession = TableSession(
        id: _currentSession!.id,
        venueId: _currentSession!.venueId,
        tableNumber: _currentSession!.tableNumber,
        startedAt: _currentSession!.startedAt,
        endedAt: _currentSession!.endedAt,
        preferencesTags: tags,
        sessionToken: _currentSession!.sessionToken,
        isActive: _currentSession!.isActive,
      );
      _saveSession();
      notifyListeners();
    }
  }

  /// Clear current session
  void clearSession() {
    _currentSession = null;
    _currentVenue = null;
    _clearSavedSession();
    notifyListeners();
  }

  /// Enable staff mode
  void enableStaffMode() {
    _isStaffMode = true;
    notifyListeners();
  }

  /// Disable staff mode
  void disableStaffMode() {
    _isStaffMode = false;
    notifyListeners();
  }

  /// Save session to local storage
  Future<void> _saveSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_currentSession != null) {
        await prefs.setString('session_id', _currentSession!.id);
        await prefs.setInt('table_number', _currentSession!.tableNumber);
        await prefs.setString('venue_id', _currentSession!.venueId);
        if (_currentVenue != null) {
          await prefs.setString('venue_name', _currentVenue!.name);
        }
      }
    } catch (e) {
      debugPrint('Error saving session: $e');
    }
  }

  /// Load session from local storage
  Future<void> loadSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionId = prefs.getString('session_id');
      final tableNumber = prefs.getInt('table_number');
      final venueId = prefs.getString('venue_id');
      final venueName = prefs.getString('venue_name');

      if (sessionId != null && tableNumber != null && venueId != null) {
        // Note: In a real app, you'd want to verify this session is still valid
        // by checking with the backend
        _currentSession = TableSession(
          id: sessionId,
          venueId: venueId,
          tableNumber: tableNumber,
          startedAt: DateTime.now(), // Placeholder
          preferencesTags: [],
          sessionToken: '',
          isActive: true,
        );

        if (venueName != null) {
          _currentVenue = Venue(id: venueId, name: venueName);
        }

        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading session: $e');
    }
  }

  /// Clear saved session from local storage
  Future<void> _clearSavedSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('session_id');
      await prefs.remove('table_number');
      await prefs.remove('venue_id');
      await prefs.remove('venue_name');
    } catch (e) {
      debugPrint('Error clearing session: $e');
    }
  }
}
