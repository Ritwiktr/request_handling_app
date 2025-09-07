import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:request_handling_app/models/request.dart';
import 'package:request_handling_app/models/user.dart';

class RequestService {
  static const String baseUrl = 'http://localhost:3000/api';

  // Stream controller for real-time updates
  final StreamController<List<Request>> _requestsController =
      StreamController<List<Request>>.broadcast();

  Stream<List<Request>> get requestsStream => _requestsController.stream;

  Future<List<Request>> getRequests(UserRole role) async {
    try {
      final userId = role == UserRole.endUser ? '1' : null;
      final queryParams = <String, String>{
        'role': role.toString().split('.').last,
        if (userId != null) 'userId': userId,
      };

      final uri =
          Uri.parse('$baseUrl/requests').replace(queryParameters: queryParams);
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        final requests =
            jsonData.map((json) => Request.fromJson(json)).toList();
        return requests;
      } else {
        throw Exception('Failed to load requests: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Request> createRequest(
      String userId, String userName, List<RequestItem> items) async {
    try {
      final uri = Uri.parse('$baseUrl/requests');
      final body = json.encode({
        'userId': userId,
        'userName': userName,
        'items': items.map((item) => item.toJson()).toList(),
      });

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 201) {
        final jsonData = json.decode(response.body);
        final newRequest = Request.fromJson(jsonData);
        _notifyListeners();
        return newRequest;
      } else {
        throw Exception('Failed to create request: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Request> updateRequestStatus(
      String requestId, List<RequestItem> updatedItems) async {
    try {
      final uri = Uri.parse('$baseUrl/requests/$requestId');
      final body = json.encode({
        'items': updatedItems.map((item) => item.toJson()).toList(),
      });

      final response = await http.put(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final updatedRequest = Request.fromJson(jsonData);
        _notifyListeners();
        return updatedRequest;
      } else {
        throw Exception('Failed to update request: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  void _notifyListeners() {
    // Trigger stream update to refresh data
    _requestsController.add([]);
  }

  // Start polling for updates
  void startPolling() {
    Timer.periodic(const Duration(seconds: 5), (timer) {
      // Trigger stream update to refresh data
      _requestsController.add([]);
    });
  }

  Future<void> sendReminder(String requestId) async {
    try {
      final uri = Uri.parse('$baseUrl/requests/$requestId/remind');

      final response = await http.post(uri);

      if (response.statusCode == 200) {
        // Trigger immediate refresh
        _requestsController.add([]);
      } else {
        throw Exception('Failed to send reminder: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  void dispose() {
    _requestsController.close();
  }
}
