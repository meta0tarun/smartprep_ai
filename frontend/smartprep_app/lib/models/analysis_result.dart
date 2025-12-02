// lib/models/analysis_result.dart
import 'dart:convert';

class AnalysisResult {
  final String? analysisId;
  final Map<String, int> topicsMap;
  final String? summary;
  final Map<String, dynamic>? raw;

  AnalysisResult({
    required this.analysisId,
    required this.topicsMap,
    this.summary,
    this.raw,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    final topicsRaw = json['topicsMap'] ?? json['topics'] ?? {};
    final Map<String, int> topicsMap = {};
    if (topicsRaw is Map) {
      topicsRaw.forEach((k, v) {
        try {
          topicsMap[k.toString()] = (v is int) ? v : int.tryParse(v.toString()) ?? 0;
        } catch (_) {
          topicsMap[k.toString()] = 0;
        }
      });
    } else if (topicsRaw is List) {
      // support fallback where topics could be list of {name,score}
      for (final e in topicsRaw) {
        if (e is Map && e.containsKey('name')) {
          final name = e['name'].toString();
          final sc = e['score'];
          topicsMap[name] = (sc is int) ? sc : int.tryParse(sc.toString()) ?? 0;
        }
      }
    }

    return AnalysisResult(
      analysisId: json['analysis_id']?.toString(),
      topicsMap: topicsMap,
      summary: json['summary']?.toString(),
      raw: json['raw'] is Map ? Map<String, dynamic>.from(json['raw']) : (json['raw'] == null ? null : {'value': json['raw']}),
    );
  }

  Map<String, dynamic> toJson() => {
    'analysis_id': analysisId,
    'topicsMap': topicsMap,
    'summary': summary,
    'raw': raw,
  };

  @override
  String toString() => jsonEncode(toJson());
}
