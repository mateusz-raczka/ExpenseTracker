import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:receipt_recognition/receipt_recognition.dart';

class ScanController extends ChangeNotifier {
  late final ReceiptRecognizer _recognizer;
  final int _nearlyCompleteThreshold = 50;

  RecognizedScanProgress _progress = RecognizedScanProgress.empty();
  RecognizedReceipt _lastReceipt;
  int _bestPercent = 0;
  bool _busy = false;
  bool _manuallyAccepted = false;

  ScanController() : _lastReceipt = RecognizedReceipt.empty() {
    final options = ReceiptOptions.fromJsonLike({
      "totalLabels": {
        "SUMA": "SUMA PLN",
        "SUMA PLN": "SUMA PLN",
        "RAZEM": "SUMA PLN",
        "DO ZAPŁATY": "SUMA PLN",
        "TOTAL": "SUMA PLN",
      },
      "ignoreKeywords": [
        "E-Bon",
        "Kod",
        "Numer",
        "Paragon",
        "Faktura",
        "Sprzedawca",
        "NIP"
        "Podatek PTU"
      ],
      "stopKeywords": ["SUMA", "RAZEM", "DO ZAPŁATY", "TOTAL", "SUMA PLN"],
    });

    _recognizer = ReceiptRecognizer(
      options: options,
      nearlyCompleteThreshold: _nearlyCompleteThreshold,
      onScanUpdate: _onScanUpdate,
      onScanComplete: _onScanComplete,
      onScanTimeout: _onScanTimeout,
    );
  }

  RecognizedReceipt get receipt => _lastReceipt;
  List<RecognizedPosition> get positions =>
      _progress.addedPositions + _progress.updatedPositions;
  int get bestPercent => _bestPercent;
  int get nearlyCompleteThreshold => _nearlyCompleteThreshold;
  bool get isBusy => _busy;
  bool get isAccepted =>
      (receipt.isValid && receipt.isConfirmed) || _manuallyAccepted;

  void resetBestPercent() {
    _bestPercent = 0;
    notifyListeners();
  }

  int _frameCount = 0;

  Future<void> processImage(InputImage image) async {
    if (_busy || isAccepted) return;

    _frameCount++;
    if (_frameCount % 1 != 0) return; // co 3 klatka

    _busy = true;
    notifyListeners();

    try {
      _lastReceipt = await _recognizer.processImage(image);
      notifyListeners();
    } catch (_) {} 
    finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> acceptCurrent() async {
    _lastReceipt = _recognizer.acceptReceipt(_lastReceipt);
    _bestPercent = 100;
    _manuallyAccepted = true;
    _busy = false;
    notifyListeners();
  }

  Future<void> disposeAsync() => _recognizer.close();

  void _onScanUpdate(RecognizedScanProgress p) {
    if (isAccepted) return;
    _progress = p;
    _bestPercent = p.estimatedPercentage.clamp(_bestPercent, 100);
    _lastReceipt = p.mergedReceipt;
    notifyListeners();
  }

  void _onScanComplete(RecognizedReceipt r) {
    if (isAccepted) return;
    _lastReceipt = r;
    _bestPercent = 100;
    notifyListeners();
  }

  void _onScanTimeout() {
    acceptCurrent();
  }
}