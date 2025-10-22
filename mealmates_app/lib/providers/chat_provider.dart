import 'package:flutter/widgets.dart';
import 'dart:async';
import '../services/database_service.dart';
import '../services/notification_service.dart';

class ChatProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final NotificationService _notificationService = NotificationService();

  List<Map<String, dynamic>> _chatRooms = [];
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription? _messagesSubscription;
  StreamSubscription? _chatRoomsSubscription;
  String? _currentChatRoomId;

  List<Map<String, dynamic>> get chatRooms => _chatRooms;
  List<Map<String, dynamic>> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get currentChatRoomId => _currentChatRoomId;

  // Load chat rooms for a user
  Future<void> loadChatRooms(String userId) async {
    _setLoading(true);
    _error = null;

    try {
      // Cancel previous subscription if exists
      await _chatRoomsSubscription?.cancel();

      // Set up the stream subscription
      _chatRoomsSubscription = _databaseService
          .streamChatRooms(userId)
          .listen(
            (chatRooms) {
              _chatRooms = chatRooms;
              _setLoading(false);
              notifyListeners();
            },
            onError: (error) {
              _error = _getReadableError(error, 'Failed to load chat rooms');
              _setLoading(false);
              notifyListeners();
            },
          );
    } catch (e) {
      _error = _getReadableError(e, 'Failed to load chat rooms');
      _setLoading(false);
      notifyListeners();
    }
  }

  // Load messages for a chat room with improved error handling
  Future<void> loadMessages(String chatRoomId) async {
    // Don't show loading if we're just switching to the same chat room
    if (_currentChatRoomId != chatRoomId) {
      _setLoading(true);
      _currentChatRoomId = chatRoomId;
    }

    _error = null;

    // Cancel previous subscription if exists
    await _messagesSubscription?.cancel();

    // Clear previous messages when switching chat rooms
    if (_currentChatRoomId != chatRoomId) {
      _messages = [];
      notifyListeners();
    }

    try {
      // First, try to get messages immediately for faster loading
      try {
        final immediateMessages = await _databaseService.getMessagesImmediately(
          chatRoomId,
        );

        if (immediateMessages.isNotEmpty) {
          _messages = immediateMessages;
          _setLoading(false);
          notifyListeners();
        }
      } catch (immediateError) {
        // Continue with stream setup even if immediate load fails
      }

      // Then set up the stream for real-time updates
      _messagesSubscription = _databaseService
          .streamMessages(chatRoomId)
          .listen(
            (messages) {
              if (_currentChatRoomId == chatRoomId) {
                _messages = messages;
                _setLoading(false);
                notifyListeners();
              }
            },
            onError: (error) {
              if (_currentChatRoomId == chatRoomId) {
                _error = _getReadableError(error);
                _setLoading(false);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  notifyListeners();
                });
              }
            },
          );

      // Set a timeout for loading state
      Timer(const Duration(seconds: 10), () {
        if (_isLoading && _currentChatRoomId == chatRoomId) {
          if (_messages.isEmpty) {
            _error =
                'Loading messages is taking longer than expected. Please check your connection.';
          }
          _setLoading(false);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            notifyListeners();
          });
        }
      });
    } catch (e) {
      if (_currentChatRoomId == chatRoomId) {
        _error = _getReadableError(e);
        _setLoading(false);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          notifyListeners();
        });
      }
    }
  }

  // Send a message with improved error handling and notifications
  Future<bool> sendMessage(
    String chatRoomId,
    Map<String, dynamic> messageData, {
    String? recipientId,
    String? recipientName,
  }) async {
    _error = null;

    try {
      // Send the message to the database
      await _databaseService.sendMessage(chatRoomId, messageData);

      // Send notification to recipient if provided
      if (recipientId != null && recipientName != null) {
        final senderName = messageData['senderName'] ?? 'Someone';
        final messageText = messageData['text'] ?? '';

        // Create notification in Firestore
        await _notificationService.createNotification(
          userId: recipientId,
          type: 'chat_message',
          title: 'New message from $senderName',
          body: messageText,
          data: {
            'chatRoomId': chatRoomId,
            'senderName': senderName,
            'message': messageText,
          },
        );
      }

      return true;
    } catch (e) {
      _error = _getReadableError(e, 'Failed to send message');
      // Defer notification to avoid setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
      return false;
    }
  }

  // Create a new chat room or get existing one
  Future<String?> createChatRoom(
    String donorId,
    String recipientId,
    String donationId, {
    String? initialMessage,
    String? recipientName,
  }) async {
    _error = null;

    try {
      final chatRoomId = await _databaseService.createChatRoom(
        donorId,
        recipientId,
        donationId,
        initialMessage: initialMessage,
        recipientName: recipientName,
      );
      return chatRoomId;
    } catch (e) {
      _error = 'Failed to create chat room: ${e.toString()}';
      // Defer notification to avoid setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
      return null;
    }
  }

  // Mark messages as read
  Future<void> markMessagesAsRead(String chatRoomId, String userId) async {
    _error = null;

    try {
      // TODO: Implement marking messages as read
      // This would update the messages in Firestore to mark them as read
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Delete a chat room
  Future<void> deleteChatRoom(String chatRoomId) async {
    _error = null;

    try {
      // TODO: Implement chat room deletion
      // This would remove the chat room from Firestore
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Get unread message count for a chat room
  int getUnreadCount(String chatRoomId, String userId) {
    return _messages
        .where(
          (message) =>
              message['senderId'] != userId &&
              (message['isRead'] == null || message['isRead'] == false),
        )
        .length;
  }

  // Get last message for a chat room
  Map<String, dynamic>? getLastMessage(String chatRoomId) {
    if (_currentChatRoomId != chatRoomId || _messages.isEmpty) {
      return null;
    }

    // Messages are ordered chronologically, so get the last one
    return _messages.isNotEmpty ? _messages.last : null;
  }

  // Retry loading messages
  Future<void> retryLoadMessages() async {
    if (_currentChatRoomId != null) {
      await loadMessages(_currentChatRoomId!);
    }
  }

  // Clear current chat
  void clearCurrentChat() {
    _currentChatRoomId = null;
    _messages = [];
    _error = null;
    _isLoading = false;
    _messagesSubscription?.cancel();
    notifyListeners();
  }

  void _setLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    }
  }

  // Convert technical errors to user-friendly messages
  String _getReadableError(dynamic error, [String? defaultMessage]) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('network') || errorString.contains('connection')) {
      return 'Network connection error. Please check your internet connection.';
    } else if (errorString.contains('permission') ||
        errorString.contains('denied')) {
      return 'Permission denied. Please check your account permissions.';
    } else if (errorString.contains('not found')) {
      return 'Chat room not found. It may have been deleted.';
    } else if (errorString.contains('timeout')) {
      return 'Request timed out. Please try again.';
    } else {
      return defaultMessage ??
          'An unexpected error occurred. Please try again.';
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearMessages() {
    _messages = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _messagesSubscription?.cancel();
    _chatRoomsSubscription?.cancel();
    super.dispose();
  }
}
