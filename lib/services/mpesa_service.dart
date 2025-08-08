import 'dart:convert';
import 'package:http/http.dart' as http;

class MpesaService {
  // Sandbox credentials
  final String consumerKey = 'ctGEgiiu2X3vFmdGxb0xzdcOp7tOOGiZQuziO18FS3lSkBGo';
  final String consumerSecret =
      'FSKG5lrtMfRJs58WWTLdrZMrDbWWE5B2u4fOkXffYx7cADHLuAjd8qMhrXwwyE5K';
  final String passkey =
      'bfb279f9aa9bdbcf158e97dd71a467cd2e0c893059b10f78e6b72ada1ed2c919';
  final String businessShortCode = '174379'; // Default for sandbox
  final String callbackUrl =
      'https://mycallback.url/path'; // replace with your callback url

  Future<String?> _getAccessToken() async {
    final String auth = base64Encode(
      utf8.encode('$consumerKey:$consumerSecret'),
    );

    final response = await http.get(
      Uri.parse(
        'https://sandbox.safaricom.co.ke/oauth/v1/generate?grant_type=client_credentials',
      ),
      headers: {'Authorization': 'Basic $auth'},
    );

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['access_token'];
    } else {
      print('Failed to get access token: ${response.body}');
      return null;
    }
  }

  Future<void> lipaNaMpesa({
    required String phoneNumber,
    required String amount,
  }) async {
    final accessToken = await _getAccessToken();
    if (accessToken == null) return;

    final timestamp = _getTimestamp();
    final password = base64Encode(
      utf8.encode('$businessShortCode$passkey$timestamp'),
    );

    final response = await http.post(
      Uri.parse(
        'https://sandbox.safaricom.co.ke/mpesa/stkpush/v1/processrequest',
      ),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken',
      },
      body: jsonEncode({
        "BusinessShortCode": businessShortCode,
        "Password": password,
        "Timestamp": timestamp,
        "TransactionType": "CustomerPayBillOnline",
        "Amount": amount,
        "PartyA": phoneNumber,
        "PartyB": businessShortCode,
        "PhoneNumber": phoneNumber,
        "CallBackURL": callbackUrl,
        "AccountReference": "EventX Payment",
        "TransactionDesc": "Ticket purchase",
      }),
    );

    print('STK Push Response: ${response.body}');
  }

  String _getTimestamp() {
    final now = DateTime.now();
    return '${now.year.toString()}'
        '${_twoDigits(now.month)}'
        '${_twoDigits(now.day)}'
        '${_twoDigits(now.hour)}'
        '${_twoDigits(now.minute)}'
        '${_twoDigits(now.second)}';
  }

  String _twoDigits(int n) => n >= 10 ? '$n' : '0$n';
}
