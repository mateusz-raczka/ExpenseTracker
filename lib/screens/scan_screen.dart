import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter_application/controllers/scan_controller.dart';
import 'package:flutter_application/screens/overlay_screen.dart';
import 'package:flutter_application/screens/receipt_result_screen.dart';
import 'package:flutter_application/services/camera_handler.mixin.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen>
    with CameraHandlerMixin<ScanScreen> {
  late final ScanController _ctrl;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _ctrl = ScanController();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    await initCamera(cameras);
    await startLiveFeed(_handleInputImage);
    _ctrl.resetBestPercent();
    if (mounted) setState(() => _initialized = true);
  }

  @override
  void dispose() {
    stopLiveFeed();
    _ctrl.disposeAsync();
    super.dispose();
  }

  Future<void> _handleInputImage(InputImage input) async {
    if (await _checkIfAccepted()) return;
    await _ctrl.processImage(input);
  }

  Future<bool> _checkIfAccepted() async {
    if (_ctrl.isAccepted) {
      await stopLiveFeed();
      if (mounted) _navigateToResult();
      return true;
    }
    return false;
  }

  void _navigateToResult() {
    final receipt = _ctrl.receipt;
    if (receipt.total?.formattedValue == null) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ReceiptResultScreen(receipt: receipt),
      ),
    );
  }

  Size? _previewImageSizePortrait() {
    final cc = cameraController;
    if (cc == null || !cc.value.isInitialized) return null;
    final s = cc.value.previewSize;
    if (s == null) return null;
    final isPortrait =
        MediaQuery.of(context).orientation == Orientation.portrait;
    return isPortrait ? Size(s.height, s.width) : Size(s.width, s.height);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final cc = cameraController;
        final pct = _ctrl.bestPercent.clamp(0, 100);
        final imageSize = _previewImageSizePortrait();

        return Scaffold(
          backgroundColor: Colors.black,
          body: !_initialized || cc == null || !cc.value.isInitialized
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    FittedBox(
                      fit: BoxFit.cover,
                      clipBehavior: Clip.hardEdge,
                      child: SizedBox(
                        width: imageSize?.width ?? 0,
                        height: imageSize?.height ?? 0,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CameraPreview(cc),
                            OverlayScreen(
                              positions: _ctrl.positions,
                              imageSize: imageSize ?? Size.zero,
                              screenSize: imageSize ?? Size.zero,
                              store: _ctrl.receipt.store,
                              totalLabel: _ctrl.receipt.totalLabel,
                              total: _ctrl.receipt.total,
                              purchaseDate: _ctrl.receipt.purchaseDate,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          LinearProgressIndicator(
                            value: pct / 100.0,
                            minHeight: 6,
                            backgroundColor: Colors.white24,
                            valueColor:
                                const AlwaysStoppedAnimation(Colors.lightGreen),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Progress: ${pct.toStringAsFixed(0)}%',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
          floatingActionButton: pct >= _ctrl.nearlyCompleteThreshold
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FloatingActionButton.extended(
                    onPressed: _ctrl.acceptCurrent,
                    icon: const Icon(Icons.done),
                    label: const Text('Accept'),
                  ),
                )
              : null,
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
        );
      },
    );
  }
}
