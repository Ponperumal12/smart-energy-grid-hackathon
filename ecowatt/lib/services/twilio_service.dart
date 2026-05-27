import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Result model for a Twilio SMS send attempt.
class TwilioSmsResult {
  final bool success;
  final String? sid;
  final String? errorMessage;

  const TwilioSmsResult({
    required this.success,
    this.sid,
    this.errorMessage,
  });
}

/// Service that communicates with the Twilio Programmable SMS REST API.
///
/// Credentials are loaded securely from a `.env` file via [flutter_dotenv]:
///   TWILIO_ACCOUNT_SID=ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx
///   TWILIO_AUTH_TOKEN=your_auth_token_here
///   TWILIO_FROM_NUMBER=+1xxxxxxxxxx
///   ALERT_TO_NUMBER=+91xxxxxxxxxx
class TwilioService {
  // ── Private helpers ────────────────────────────────────────────────────────

  /// Reads a required key from the loaded .env file.
  static String _env(String key) {
    final value = dotenv.env[key];
    if (value == null || value.isEmpty) {
      throw StateError(
        'Missing required environment variable "$key". '
        'Make sure it is defined in your .env file.',
      );
    }
    return value;
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Sends a HIGH-SEVERITY energy leak SMS alert via Twilio.
  ///
  /// [deviceName]  – The appliance that triggered the anomaly.
  /// [severity]    – A human-readable label such as "High" or "Critical".
  /// [costPerDay]  – Optional daily cost waste for a richer message body.
  static Future<TwilioSmsResult> sendLeakAlert({
    required String deviceName,
    required String severity,
    double costPerDay = 12.40,
  }) async {
    try {
      final accountSid = _env('TWILIO_ACCOUNT_SID');
      final authToken  = _env('TWILIO_AUTH_TOKEN');
      final fromNumber = _env('TWILIO_FROM_NUMBER');
      final toNumber   = _env('ALERT_TO_NUMBER');

      final uri = Uri.parse(
        'https://api.twilio.com/2010-04-01/Accounts/$accountSid/Messages.json',
      );

      final body =
          'ALERT: $severity Severity Energy Leak detected in your $deviceName. '
          'Potential waste: \$${costPerDay.toStringAsFixed(2)}/day. '
          'Please check the Eco-Pulse app.';

      final response = await http.post(
        uri,
        headers: {
          'Authorization':
              'Basic ${base64Encode(utf8.encode('$accountSid:$authToken'))}',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'From': fromNumber,
          'To':   toNumber,
          'Body': body,
        },
      );

      if (response.statusCode == 201) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return TwilioSmsResult(success: true, sid: json['sid'] as String?);
      } else {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return TwilioSmsResult(
          success: false,
          errorMessage: json['message'] as String? ?? 'HTTP ${response.statusCode}',
        );
      }
    } catch (e) {
      return TwilioSmsResult(success: false, errorMessage: e.toString());
    }
  }
}
