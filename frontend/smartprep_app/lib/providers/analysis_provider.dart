// lib/providers/analysis_provider.dart
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/analysis_result.dart';
import '../core/constants.dart';

class AnalysisProvider with ChangeNotifier {
  AnalysisResult? _result;
  bool _isUploading = false;
  bool _isProcessing = false;
  String? _lastError;
  double _uploadProgress = 0.0;

  CancelToken? _cancelToken;

  AnalysisResult? get result => _result;
  bool get isUploading => _isUploading;
  bool get isProcessing => _isProcessing;
  String? get lastError => _lastError;
  double get uploadProgress => _uploadProgress;

  // keep a default Dio instance for general-purpose calls (not used for upload)
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 60),
    receiveTimeout: const Duration(seconds: 120),
  ));

  /// Upload a single file
  Future<void> analyzeFile(File file, {String? backendUrl}) async {
    await analyzeFiles([file], backendUrl: backendUrl);
  }

  /// Upload multiple files. This will call /analyze-llm-batch if more than one file,
  /// otherwise /analyze-llm.
  Future<void> analyzeFiles(List<File> files, {String? backendUrl}) async {
    _lastError = null;
    _uploadProgress = 0.0;
    _isUploading = true;
    _isProcessing = true;
    _cancelToken = CancelToken();
    notifyListeners();

    // Resolve and normalize base URL
    final provided = (backendUrl != null && backendUrl.trim().isNotEmpty) ? backendUrl.trim() : Constants.BACKEND_BASE_URL;
    String normalizedBase = provided;

    if (!normalizedBase.startsWith('http://') && !normalizedBase.startsWith('https://')) {
      // If missing scheme, assume https (safer for production)
      normalizedBase = 'https://$normalizedBase';
    }

    if (normalizedBase.endsWith('/')) {
      normalizedBase = normalizedBase.substring(0, normalizedBase.length - 1);
    }

    // Use a local Dio instance configured with the normalized base URL to avoid accidental double slashes
    final dio = Dio(BaseOptions(
      baseUrl: normalizedBase,
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 120),
    ));

    final endpoint = files.length > 1 ? '/analyze-llm-batch' : '/analyze-llm';

    try {
      // Build form data
      final form = FormData();
      if (files.length > 1) {
        for (final f in files) {
          final name = f.path.split(Platform.pathSeparator).last;
          form.files.add(MapEntry(
            'files',
            MultipartFile.fromFileSync(f.path, filename: name),
          ));
        }
      } else {
        final f = files.first;
        final name = f.path.split(Platform.pathSeparator).last;
        form.files.add(MapEntry(
          'file',
          MultipartFile.fromFileSync(f.path, filename: name),
        ));
      }

      // debug: print target url (helps trace double-slash issues)
      if (kDebugMode) {
        // will print e.g. Posting to https://host/analyze-llm-batch
        print('AnalysisProvider: Posting to $normalizedBase$endpoint');
      }

      final response = await dio.post(
        endpoint, // relative path, Dio will combine with baseUrl
        data: form,
        options: Options(
          headers: {
            'Accept': 'application/json',
          },
          contentType: 'multipart/form-data',
        ),
        onSendProgress: (count, total) {
          if (total > 0) {
            _uploadProgress = count / total;
          } else {
            _uploadProgress = 0.0;
          }
          notifyListeners();
        },
        cancelToken: _cancelToken,
      );

      // parse
      if (response.statusCode == 200) {
        final Map<String, dynamic> json = (response.data is Map)
            ? Map<String, dynamic>.from(response.data)
            : (response.data is String ? {'raw': response.data} : {});
        _result = AnalysisResult.fromJson(json);
        _lastError = null;
      } else {
        _lastError = 'Server returned ${response.statusCode}';
        _result = AnalysisResult(analysisId: null, topicsMap: {"Error": 1}, summary: null, raw: {'status': response.statusCode});
      }
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        _lastError = 'Upload cancelled';
      } else if (e.response != null) {
        // try to capture server error body
        try {
          _lastError = 'Server error ${e.response?.statusCode}: ${e.response?.data}';
        } catch (_) {
          _lastError = 'Server error ${e.response?.statusCode}';
        }
      } else {
        _lastError = e.message;
      }
      _result = AnalysisResult(analysisId: null, topicsMap: {"Error": 1}, summary: null, raw: {'error': _lastError});
    } catch (e) {
      _lastError = e.toString();
      _result = AnalysisResult(analysisId: null, topicsMap: {"Error": 1}, summary: null, raw: {'error': _lastError});
    } finally {
      _isUploading = false;
      _isProcessing = false;
      _uploadProgress = 0.0;
      _cancelToken = null;
      notifyListeners();
    }
  }

  void cancelUpload() {
    if (_cancelToken != null && !_cancelToken!.isCancelled) {
      _cancelToken!.cancel("Operation cancelled by user");
    }
  }

  void clearResult() {
    _result = null;
    _lastError = null;
    notifyListeners();
  }
}
