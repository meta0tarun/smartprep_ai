// lib/screens/processing_screen.dart
import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/analysis_provider.dart';
import '../core/ad_manager.dart';
import '../core/constants.dart';

/// Processing screen with an attractive minimal UI.
/// - Supports single File or List<File> passed via Navigator arguments
/// - Uses AnalysisProvider.analyzeFile / analyzeFiles which expose upload progress
/// - Shows elapsed time, upload progress, error UI, and interstitial ad before navigating to Insights
class ProcessingScreen extends StatefulWidget {
  const ProcessingScreen({Key? key}) : super(key: key);

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> with SingleTickerProviderStateMixin {
  bool _started = false;
  late final Stopwatch _stopwatch;
  Timer? _timer;
  String _elapsed = '00:00';
  bool _showingAd = false;
  Object? _sourceArg; // either File or List<File>

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _startTimer() {
    _stopwatch.reset();
    _stopwatch.start();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final s = _stopwatch.elapsed.inSeconds;
      final mm = (s ~/ 60).toString().padLeft(2, '0');
      final ss = (s % 60).toString().padLeft(2, '0');
      setState(() => _elapsed = '$mm:$ss');
    });
  }

  Future<void> _runAnalysis() async {
    if (_sourceArg == null) return;
    final provider = Provider.of<AnalysisProvider>(context, listen: false);

    // Reset flags
    setState(() {
      _showingAd = false;
    });

    // Start timer and kick off upload/analysis
    _startTimer();

    try {
      if (_sourceArg is List<File>) {
        final files = List<File>.from(_sourceArg as List<File>);
        await provider.analyzeFiles(
          files,
          backendUrl: Constants.BACKEND_BASE_URL,
        );
      } else if (_sourceArg is File) {
        final file = _sourceArg as File;
        await provider.analyzeFile(
          file,
          backendUrl: Constants.BACKEND_BASE_URL,
        );
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Unsupported argument for analysis')));
        return;
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    finally {
      // stop timer
      _stopwatch.stop();
      _timer?.cancel();
    }

    // If provider reports an error, show a message and remain on screen (user can retry)
    if (!mounted) return;
    final lastError = provider.lastError;
    if (lastError != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Analysis failed: $lastError')));
      return;
    }

    // Success — show interstitial ad and then navigate to insights
    setState(() => _showingAd = true);
    AdManager.showInterstitial(() {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/insights');
    });

    // Safety reset for UI flag if ad flow stalls
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _showingAd = false);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;

    _sourceArg = ModalRoute.of(context)!.settings.arguments;

    if (_sourceArg == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No file(s) provided for analysis')));
        Navigator.pop(context);
      });
      return;
    }

    // Start analysis asynchronously
    Future.microtask(() => _runAnalysis());
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AnalysisProvider>(context);
    final processing = provider.isProcessing;
    final bgStart = const Color(0xFF5B86E5);
    final bgEnd = const Color(0xFF36D1DC);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            // prevent back while a request is in progress
            if (processing || provider.isUploading) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Analysis in progress — please wait')));
              return;
            }
            Navigator.pop(context);
          },
        ),
        title: const Text('Processing'),
      ),
      body: Stack(
        children: [
          Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [bgStart, bgEnd], begin: Alignment.topLeft, end: Alignment.bottomRight))),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                children: [
                  const SizedBox(height: 6),
                  // Card with progress
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withOpacity(0.06)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                // Circular progress ring
                                _ProgressRing(isActive: processing || provider.isUploading),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        provider.isUploading
                                            ? 'Uploading files'
                                            : (processing ? 'Analyzing your papers' : 'Finalizing'),
                                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        provider.isUploading
                                            ? 'Uploading to server…'
                                            : (processing ? 'Extracting text • Classifying topics' : 'Almost done — preparing insights'),
                                        style: TextStyle(color: Colors.white70),
                                      ),
                                    ],
                                  ),
                                ),
                                // elapsed time
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('Elapsed', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                    const SizedBox(height: 6),
                                    Text(_elapsed, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            // Steps indicator
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _StepDot(label: 'Upload', done: !provider.isUploading),
                                _StepDot(label: 'OCR', done: provider.result != null || !processing),
                                _StepDot(label: 'Topics', done: provider.result != null),
                                _StepDot(label: 'Done', done: !processing && provider.result != null),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Error area (if any)
                            if (provider.lastError != null)
                              Column(
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.error_outline, color: Colors.amberAccent),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text('Error: ${provider.lastError}', style: const TextStyle(color: Colors.amberAccent)),
                                      )
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: OutlinedButton(
                                          onPressed: processing || provider.isUploading ? null : () => _runAnalysis(),
                                          child: const Text('Retry'),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextButton(
                                          onPressed: processing || provider.isUploading ? null : () => Navigator.pop(context),
                                          child: const Text('Cancel'),
                                        ),
                                      )
                                    ],
                                  )
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Large hint / progress area (upload progress, processing, ad, success, error)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (provider.isUploading)
                            Column(
                              children: [
                                SizedBox(
                                  width: 120,
                                  height: 120,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      CircularProgressIndicator(
                                        strokeWidth: 8,
                                        value: provider.uploadProgress.clamp(0.0, 1.0),
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withOpacity(0.95)),
                                      ),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.upload_file, size: 34, color: Colors.white70),
                                          const SizedBox(height: 6),
                                          Text('${(provider.uploadProgress * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text('Uploading files…', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 8),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 36),
                                  child: LinearProgressIndicator(
                                    value: provider.uploadProgress.clamp(0.0, 1.0),
                                    minHeight: 6,
                                    backgroundColor: Colors.white24,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text('Uploading — ${(provider.uploadProgress * 100).toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white70)),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    OutlinedButton(
                                      onPressed: provider.isUploading ? () => provider.cancelUpload() : null,
                                      child: const Text('Cancel Upload'),
                                    ),
                                  ],
                                ),
                              ],
                            )
                          else if (provider.isProcessing)
                            Column(
                              children: [
                                SizedBox(
                                  width: 120,
                                  height: 120,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      CircularProgressIndicator(strokeWidth: 8, valueColor: AlwaysStoppedAnimation<Color>(Colors.white.withOpacity(0.9))),
                                      const Icon(Icons.autorenew, size: 40, color: Colors.white70),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                const Text('Processing…', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 8),
                                const Text('This may take a few seconds to a minute depending on file size.', style: TextStyle(color: Colors.white70), textAlign: TextAlign.center),
                              ],
                            )
                          else if (_showingAd)
                              Column(
                                children: [
                                  const Icon(Icons.ondemand_video, size: 48, color: Colors.white70),
                                  const SizedBox(height: 12),
                                  const Text('Showing an ad', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 6),
                                  const Text('You will see results after the ad closes.', style: TextStyle(color: Colors.white70)),
                                ],
                              )
                            else if (provider.lastError != null)
                                Column(
                                  children: [
                                    const Icon(Icons.error_outline, size: 48, color: Colors.amberAccent),
                                    const SizedBox(height: 12),
                                    Text('Analysis failed', style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.w700)),
                                    const SizedBox(height: 8),
                                    Text(provider.lastError ?? 'Unknown error', style: const TextStyle(color: Colors.white70), textAlign: TextAlign.center),
                                    const SizedBox(height: 18),
                                    OutlinedButton(onPressed: provider.isProcessing || provider.isUploading ? null : _runAnalysis, child: const Text('Retry')),
                                  ],
                                )
                              else if (provider.result != null)
                                  Column(
                                    children: [
                                      const Icon(Icons.check_circle_outline, size: 64, color: Colors.white70),
                                      const SizedBox(height: 12),
                                      const Text('Ready', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                                      const SizedBox(height: 8),
                                      const Text('Tap below to view your insights.', style: TextStyle(color: Colors.white70)),
                                      const SizedBox(height: 18),
                                      ElevatedButton(
                                        onPressed: () => Navigator.pushReplacementNamed(context, '/insights'),
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 12),
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        ),
                                        child: const Text('View Insights'),
                                      )
                                    ],
                                  )
                                else
                                  Column(
                                    children: const [
                                      Icon(Icons.info_outline, size: 48, color: Colors.white70),
                                      SizedBox(height: 12),
                                      Text('Preparing analysis', style: TextStyle(color: Colors.white70)),
                                    ],
                                  ),
                        ],
                      ),
                    ),
                  ),

                  // small footer / cancel action
                  Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: provider.isProcessing || provider.isUploading ? null : () => Navigator.pop(context),
                          child: Text(provider.isProcessing || provider.isUploading ? 'Cancel (disabled)' : 'Back'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small ring shown on left of the processing card
class _ProgressRing extends StatelessWidget {
  final bool isActive;
  const _ProgressRing({required this.isActive});

  @override
  Widget build(BuildContext context) {
    final gradient = const SweepGradient(colors: [Color(0xFFFFFFFF), Color(0xB3FFFFFF)]);
    return Container(
      width: 64,
      height: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // outer ring
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: gradient,
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.04),
            ),
            child: Icon(isActive ? Icons.autorenew : Icons.done, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

/// Small step dot used for the 4-step progress indicator
class _StepDot extends StatelessWidget {
  final String label;
  final bool done;
  const _StepDot({required this.label, required this.done});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? Colors.white : Colors.white.withOpacity(0.12),
          ),
          child: done ? const Icon(Icons.check, size: 10, color: Colors.black) : null,
        ),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}
