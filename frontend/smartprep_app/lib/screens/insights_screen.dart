// lib/screens/insights_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/analysis_provider.dart';
import '../models/analysis_result.dart';

class InsightsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AnalysisProvider>(context);
    final AnalysisResult? result = provider.result;
    final topics = result?.topicsMap ?? {};

    final entries = topics.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: Text('Insights')),
      body: result == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('No analysis available. Please upload and analyze papers.'),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Top Topics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        if (entries.isEmpty)
                          Text('No topics detected.', style: TextStyle(color: Colors.grey[700]))
                        else
                          ...entries.take(10).map((e) {
                            final pct = (topics.values.isEmpty) ? 0.0 : (e.value / (topics.values.reduce((a, b) => a + b)));
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(e.key, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                                        SizedBox(height: 6),
                                        LinearProgressIndicator(
                                          value: pct.clamp(0.0, 1.0),
                                          minHeight: 8,
                                          backgroundColor: Colors.grey.shade300,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text('${e.value}', style: TextStyle(fontWeight: FontWeight.w700)),
                                ],
                              ),
                            );
                          }).toList(),
                        SizedBox(height: 12),
                        if (result!.summary != null && (result.summary?.trim().isNotEmpty ?? false))
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Summary', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              SizedBox(height: 6),
                              Text(result.summary!, style: TextStyle(color: Colors.grey[800])),
                            ],
                          ),
                        SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () {
                            // optional: watch rewarded ad to unlock more details
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Detailed breakdown locked behind rewarded ad (demo).')),
                            );
                          },
                          child: Text('Watch ad to unlock detailed breakdown'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
