import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class CurrencySnapshot {
  const CurrencySnapshot({
    required this.rate,
    required this.history,
    this.updatedAt,
    this.fromCache = false,
  });

  final double rate;
  final List<CurrencyPoint> history;
  final DateTime? updatedAt;
  final bool fromCache;
}

class CurrencyPoint {
  const CurrencyPoint(this.date, this.rate);

  final DateTime date;
  final double rate;
}

class CurrencyService {
  CurrencyService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<CurrencySnapshot> load(String from, String to) async {
    if (from == to) {
      return CurrencySnapshot(
        rate: 1,
        history: [CurrencyPoint(DateTime.now(), 1)],
      );
    }

    final now = DateTime.now().toUtc();
    final start = now.subtract(const Duration(days: 29));
    final latestUri = Uri.https('api.frankfurter.app', '/latest', {
      'amount': '1',
      'from': from,
      'to': to,
    });
    final historyUri = Uri.https(
      'api.frankfurter.app',
      '/${DateFormat('yyyy-MM-dd').format(start)}..${DateFormat('yyyy-MM-dd').format(now)}',
      {'from': from, 'to': to},
    );

    final responses = await Future.wait([
      _client.get(latestUri).timeout(const Duration(seconds: 12)),
      _client.get(historyUri).timeout(const Duration(seconds: 12)),
    ]);
    if (responses.any((response) => response.statusCode != 200)) {
      throw const FormatException(
        'The exchange-rate service is temporarily unavailable.',
      );
    }

    final latestJson = jsonDecode(responses[0].body) as Map<String, dynamic>;
    final latestRates = latestJson['rates'] as Map<String, dynamic>?;
    final rate = (latestRates?[to] as num?)?.toDouble();
    if (rate == null) {
      throw const FormatException('No rate was returned for this pair.');
    }

    final historyJson = jsonDecode(responses[1].body) as Map<String, dynamic>;
    final ratesByDate = historyJson['rates'] as Map<String, dynamic>? ?? {};
    final points = ratesByDate.entries.map((entry) {
      final dailyRates = entry.value as Map<String, dynamic>;
      return CurrencyPoint(
        DateTime.parse(entry.key),
        (dailyRates[to] as num).toDouble(),
      );
    }).toList()..sort((a, b) => a.date.compareTo(b.date));

    return CurrencySnapshot(
      rate: rate,
      history: points,
      updatedAt: DateTime.now(),
    );
  }

  void close() => _client.close();
}
