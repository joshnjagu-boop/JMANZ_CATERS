import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../configs/app_constants.dart';

enum PaymentPhase { idle, sending, waiting, success, failed }

class PaymentController extends ChangeNotifier {
  PaymentPhase _phase = PaymentPhase.idle;
  String? _message;
  String? _receipt;
  String? _checkoutId;
  Timer? _timer;
  int _polls = 0;
  bool _disposed = false;

  PaymentPhase get phase => _phase;
  String? get message => _message;
  String? get receipt => _receipt;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }

  /// Sends the STK push, then starts checking for the result.
  Future<void> pay(int orderId, String phone) async {
    _phase = PaymentPhase.sending;
    _message = null;
    _notify();

    try {
      final response = await http
          .post(
            Uri.parse('${AppConstants.apiUrl}/stk_push.php'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'order_id': orderId, 'phone': phone}),
          )
          .timeout(const Duration(seconds: 40));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] == true) {
        _checkoutId = data['checkout_request_id'] as String?;
        _phase = PaymentPhase.waiting;
        _message = 'Enter your M-Pesa PIN on your phone to complete payment.';
        _notify();
        _startPolling();
      } else {
        _phase = PaymentPhase.failed;
        _message = data['message'] ?? 'Could not start the payment';
        _notify();
      }
    } catch (e) {
      _phase = PaymentPhase.failed;
      _message = 'Could not reach the server. Check your connection.';
      _notify();
    }
  }

  void _startPolling() {
    _timer?.cancel();
    _polls = 0;
    _timer = Timer.periodic(const Duration(seconds: 4), (t) async {
      _polls++;
      await _checkStatus();
      if (_phase != PaymentPhase.waiting) {
        t.cancel();
      } else if (_polls >= 15) {
        t.cancel();
        _message = 'Still waiting for M-Pesa. You can retry or cancel.';
        _notify();
      }
    });
  }

  Future<void> _checkStatus() async {
    if (_checkoutId == null) return;
    try {
      final response = await http
          .get(
            Uri.parse(
              '${AppConstants.apiUrl}/payment_status.php?checkout_request_id=$_checkoutId',
            ),
          )
          .timeout(const Duration(seconds: 40));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final status = data['status'];
      if (status == 'success') {
        _receipt = data['receipt'] as String?;
        _phase = PaymentPhase.success;
        _notify();
      } else if (status == 'failed') {
        _phase = PaymentPhase.failed;
        _message = 'The payment was not completed.';
        _notify();
      }
    } catch (_) {
      // Ignore one failed check; the next tick tries again.
    }
  }

  /// DEMO ONLY: stands in for the customer entering their PIN.
  Future<void> simulate() async {
    if (_checkoutId == null) return;
    try {
      final response = await http
          .post(
            Uri.parse('${AppConstants.apiUrl}/simulate_payment.php'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'checkout_request_id': _checkoutId}),
          )
          .timeout(const Duration(seconds: 20));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['success'] == true) {
        _timer?.cancel();
        _receipt = data['receipt'] as String?;
        _phase = PaymentPhase.success;
        _notify();
      }
    } catch (_) {
      _message = 'Demo payment failed. Try again.';
      _notify();
    }
  }

  void cancel() {
    _timer?.cancel();
    _phase = PaymentPhase.idle;
    _message = null;
    _notify();
  }
}
