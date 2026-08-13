import 'dart:convert';

enum UnitSystem { metric, imperial }

enum AppLanguage { english, filipino }

class MaterialOption {
  const MaterialOption(this.name, this.density);

  final String name;
  final double density;
}

const materialOptions = <MaterialOption>[
  MaterialOption('Carbon steel', 7.85),
  MaterialOption('Stainless steel', 8.00),
  MaterialOption('Aluminum', 2.70),
  MaterialOption('Copper', 8.96),
  MaterialOption('Brass', 8.50),
  MaterialOption('Galvanized steel', 7.85),
  MaterialOption('Custom material', 7.85),
];

class CalculationRecord {
  const CalculationRecord({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
    required this.details,
    required this.createdAt,
    this.project = '',
  });

  final String id;
  final String title;
  final String category;
  final String summary;
  final Map<String, String> details;
  final DateTime createdAt;
  final String project;

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'summary': summary,
    'details': details,
    'createdAt': createdAt.toIso8601String(),
    'project': project,
  };

  factory CalculationRecord.fromJson(Map<String, Object?> json) {
    return CalculationRecord(
      id: json['id']! as String,
      title: json['title']! as String,
      category: json['category']! as String,
      summary: json['summary']! as String,
      details: Map<String, String>.from(json['details']! as Map),
      createdAt: DateTime.parse(json['createdAt']! as String),
      project: json['project'] as String? ?? '',
    );
  }

  static String encodeList(List<CalculationRecord> records) =>
      jsonEncode(records.map((record) => record.toJson()).toList());

  static List<CalculationRecord> decodeList(String? source) {
    if (source == null || source.isEmpty) return [];
    try {
      return (jsonDecode(source) as List)
          .map(
            (item) => CalculationRecord.fromJson(
              Map<String, Object?>.from(item as Map),
            ),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }
}

class CurrencyCacheEntry {
  const CurrencyCacheEntry({
    required this.from,
    required this.to,
    required this.rate,
    required this.updatedAt,
  });

  final String from;
  final String to;
  final double rate;
  final DateTime updatedAt;

  String get pair => '$from-$to';

  Map<String, Object> toJson() => {
    'from': from,
    'to': to,
    'rate': rate,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory CurrencyCacheEntry.fromJson(Map<String, Object?> json) =>
      CurrencyCacheEntry(
        from: json['from']! as String,
        to: json['to']! as String,
        rate: (json['rate']! as num).toDouble(),
        updatedAt: DateTime.parse(json['updatedAt']! as String),
      );
}
