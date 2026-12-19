import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sugar_ai/theme/app_theme.dart';
import 'package:sugar_ai/services/health_api_service.dart';
import 'package:sugar_ai/screens/treatment_details_screen.dart';
import 'package:sugar_ai/l10n/app_localizations.dart';
import 'package:sugar_ai/models/treatment_recommendation.dart';
import 'dart:async';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class DiseaseScannerScreen extends StatefulWidget {
  const DiseaseScannerScreen({super.key});

  @override
  State<DiseaseScannerScreen> createState() => _DiseaseScannerScreenState();
}

class _DiseaseScannerScreenState extends State<DiseaseScannerScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  CameraController? _controller;
  final HealthApiService _apiService = HealthApiService();
  final ImagePicker _picker = ImagePicker();

  late AnimationController _animationController;
  late Animation<double> _scanAnimation;

  bool _isCameraInitialized = false;
  bool _isAnalyzing = false;
  bool _isFlashOn = false;
  String? _imagePath;
  String? _result;
  double? _confidence;
  String? _status;
  String? _message;
  String _analysisStatus = "";
  int _statusIndex = 0;
  Timer? _statusTimer;

  final List<String> _statusMessages = [
    "Uploading leaf image...",
    "Connecting to AI server...",
    "AI is analyzing patterns...",
    "Running diagnosis...",
    "Still working, please wait...",
    "Finalizing results...",
  ];

  void _startStatusTimer() {
    _statusIndex = 0;
    _analysisStatus = _statusMessages[0];
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted && _isAnalyzing) {
        setState(() {
          _statusIndex = (_statusIndex + 1) % _statusMessages.length;
          _analysisStatus = _statusMessages[_statusIndex];
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.repeat(reverse: true);

    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _animationController.dispose();
    _controller?.dispose();
    _statusTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Handle camera resource management on resume/pause
    if (_controller == null || !_controller!.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      _controller?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      if (_controller != null) {
        _initializeCamera(); // Re-init
      }
    }
  }

  Future<void> _initializeCamera() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        _controller = CameraController(
          cameras[0],
          ResolutionPreset.high,
          enableAudio: false,
        );

        try {
          await _controller!.initialize();
          if (mounted) {
            setState(() {
              _isCameraInitialized = true;
            });
          }
        } catch (e) {
          debugPrint("Camera initialize error: $e");
        }
      }
    } else {
      // Permission denied
      debugPrint("Camera permission denied");
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    try {
      if (_isFlashOn) {
        await _controller!.setFlashMode(FlashMode.off);
        setState(() {
          _isFlashOn = false;
        });
      } else {
        await _controller!.setFlashMode(FlashMode.torch);
        setState(() {
          _isFlashOn = true;
        });
      }
    } catch (e) {
      debugPrint("Error toggling flash: $e");
    }
  }

  Future<void> _analyzeImage() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (_isAnalyzing) return;

    try {
      final image = await _controller!.takePicture();

      // Compress the camera image to significantly reduce upload time
      final compressedPath = await _compressFile(image.path);

      if (mounted) {
        setState(() {
          _imagePath = compressedPath ?? image.path;
        });
      }
      await _performDiagnosis(_imagePath!);
    } catch (e) {
      _handleError(e);
    }
  }

  Future<String?> _compressFile(String path) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final targetPath = p.join(
        tempDir.path,
        "temp_${DateTime.now().millisecondsSinceEpoch}.jpg",
      );

      var result = await FlutterImageCompress.compressAndGetFile(
        path,
        targetPath,
        quality: 70,
        minWidth: 800,
        minHeight: 800,
      );

      return result?.path;
    } catch (e) {
      debugPrint("Compression error: $e");
      return null;
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      // Best Practice: Quality 85 and MaxWidth 1024 significantly reduce upload time
      // without affecting AI accuracy, helping avoid Cloudflare 524 timeouts.
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (image == null) return;

      if (_isAnalyzing) return;
      if (mounted) {
        setState(() {
          _imagePath = image.path;
        });
      }
      await _performDiagnosis(image.path);
    } catch (e) {
      _handleError(e);
    }
  }

  Future<void> _performDiagnosis(String path) async {
    setState(() {
      _isAnalyzing = true;
      _result = null;
      _startStatusTimer();
    });

    try {
      final diagnosis = await _apiService.diagnoseImage(path);

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _statusTimer?.cancel();
          _status = diagnosis['status']?.toString() ?? 'Success';

          if (_status == 'Success') {
            _result = diagnosis['disease']?.toString() ?? "Unknown";
            String confRaw = diagnosis['confidence']?.toString() ?? "0%";
            confRaw = confRaw.replaceAll('%', '').trim();
            double confVal = double.tryParse(confRaw) ?? 0.0;
            _confidence = confVal / 100.0;
            _message = null;
          } else {
            _result = "Unknown";
            _confidence = 0.0;
            _message =
                diagnosis['message']?.toString() ??
                "Unable to identify disease.";
          }
        });
        _showResultDialog();
      }
    } catch (e) {
      _handleError(e);
    }
  }

  void _handleError(dynamic e) {
    if (mounted) {
      setState(() {
        _isAnalyzing = false;
        _statusTimer?.cancel();
      });

      String errorMsg = e.toString().replaceFirst('Exception: ', '');

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: "RETRY",
            textColor: Colors.white,
            onPressed: () {
              if (_imagePath != null) {
                _performDiagnosis(_imagePath!);
              }
            },
          ),
        ),
      );
    }
    debugPrint("Scanner Error: $e");
  }

  Future<void> _showResultDialog() async {
    final loc = AppLocalizations.of(context)!;
    final isSuccess =
        _status == 'Success' && _result != 'Unknown' && _result != null;

    // Get localized recommendation object
    final rec = TreatmentRecommendation.getRecommendation(
      _result ?? "Unknown",
      loc,
    );
    final isHealthy = isSuccess && rec.disease == loc.scanDiseaseHealthy;

    final showDetails = await showModalBottomSheet<bool>(
      isScrollControlled: true,
      useSafeArea: true,
      context: context,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.85,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Icon(
                    isHealthy
                        ? Icons.check_circle
                        : (isSuccess
                            ? Icons.warning_amber_rounded
                            : Icons.info_outline),
                    color:
                        isHealthy
                            ? AppTheme.forestGreen
                            : (isSuccess ? Colors.orange : Colors.blue),
                    size: 50,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    isHealthy
                        ? loc.cropIsHealthy
                        : (isSuccess ? loc.diseaseDetected : loc.analysisInfo),
                    style: AppTheme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  if (isSuccess) ...[
                    Text(
                      rec.disease,
                      style: AppTheme.textTheme.displayLarge?.copyWith(
                        fontSize: 28,
                        color:
                            isHealthy ? AppTheme.forestGreen : Colors.red[800],
                      ),
                    ),
                    Text(
                      "${loc.scanConfidence}${(_confidence != null ? (_confidence! * 100).toStringAsFixed(1) : "0.0")}%",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ] else ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        _message ?? loc.unableToIdentify,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                  if (!isSuccess)
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(loc.retryBtn),
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isSuccess ? AppTheme.forestGreen : Colors.blueGrey,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(
                        isSuccess && !isHealthy
                            ? loc.curativeMeasures
                            : loc.preventiveMeasures,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );

    if (mounted && showDetails == true) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => TreatmentDetailsScreen(
                predictedDisease: _result ?? 'Unknown',
                confidence: _confidence ?? 0.0,
                imagePath: _imagePath,
                generalOnly: !isSuccess,
              ),
        ),
      );
    }

    if (mounted) {
      setState(() {
        _imagePath = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // If loc is null here (sometimes early), fallback gracefully, but typical is non-null
    final loc = AppLocalizations.of(context);

    if (!_isCameraInitialized) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.camera_alt_outlined,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              Text(loc?.initializingCamera ?? "Initializing Camera..."),
              TextButton(
                onPressed: _initializeCamera,
                child: Text(loc?.retryBtn ?? "Retry"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _imagePath != null
              ? Image.file(File(_imagePath!), fit: BoxFit.cover)
              : CameraPreview(_controller!),

          // Scanning Overlay
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.leafGreen, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    // Corners
                    Positioned(top: 0, left: 0, child: _buildCorner(0)),
                    Positioned(top: 0, right: 0, child: _buildCorner(1)),
                    Positioned(bottom: 0, left: 0, child: _buildCorner(2)),
                    Positioned(bottom: 0, right: 0, child: _buildCorner(3)),

                    if (_isAnalyzing)
                      AnimatedBuilder(
                        animation: _scanAnimation,
                        builder: (context, child) {
                          return Positioned(
                            top:
                                _scanAnimation.value *
                                246, // scanning line position
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 4,
                              decoration: BoxDecoration(
                                color: AppTheme.leafGreen,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.leafGreen.withOpacity(0.8),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Header
          Positioned(
            top: 0,
            left: 20,
            right: 20,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: _toggleFlash,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color:
                              _isFlashOn
                                  ? AppTheme.forestGreen.withOpacity(0.8)
                                  : Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _isFlashOn ? Icons.flash_on : Icons.flash_off,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _isFlashOn ? "On" : "Off",
                              style: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "AI Scanner Active",
                        style: TextStyle(color: AppTheme.leafGreen),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Analyze Buttons
          Positioned(
            bottom: 120, // Above bottom nav
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 60), // Balance out the row
                // Main Camera Capture
                GestureDetector(
                  onTap: _analyzeImage,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.forestGreen, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.forestGreen.withOpacity(0.4),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.search,
                      size: 32,
                      color: AppTheme.forestGreen,
                    ),
                  ),
                ),
                const SizedBox(width: 30),
                // Gallery Upload Button
                GestureDetector(
                  onTap: _pickImageFromGallery,
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white54, width: 2),
                    ),
                    child: const Icon(
                      Icons.photo_library,
                      size: 24,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Positioned(
            bottom: 90,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                _isAnalyzing
                    ? _analysisStatus
                    : (loc?.tapToAnalyze ?? "Tap to Analyze Leaf"),
                style: const TextStyle(
                  color: Colors.white70,
                  shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner(int index) {
    // 0: TL, 1: TR, 2: BL, 3: BR
    return Container(); // Placeholder for corner decorations if needed
    // Simplified for now with border on container
  }
}
