import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/theme/motion_tokens.dart';
import '../../../core/theme/neon_tokens.dart';
import '../../../core/utils/image_compressor.dart';
import '../../../core/widgets/neon_border.dart';
import '../../../app/theme/app_theme.dart';

class CameraScreen extends StatefulWidget {
  final String groupId;
  final String challengeId;
  final bool isReplace;

  const CameraScreen({
    super.key,
    required this.groupId,
    required this.challengeId,
    this.isReplace = false,
  });

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  final ImagePicker _picker = ImagePicker();
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  int _selectedCameraIndex = 0;
  bool _isCameraInitialized = false;
  bool _isCapturing = false;
  bool _isPermanentlyDenied = false;
  String? _cameraError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }
    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _setupCameraController(cameraController.description);
    }
  }

  Future<void> _initCamera() async {
    setState(() {
      _cameraError = null;
      _isPermanentlyDenied = false;
    });

    try {
      if (!kIsWeb) {
        final status = await Permission.camera.request();
        if (status.isPermanentlyDenied) {
          if (mounted) {
            setState(() {
              _isPermanentlyDenied = true;
              _cameraError =
                  'Camera permission is turned off. Open App Settings to grant access, or choose a photo from your library.';
            });
          }
          return;
        } else if (status.isDenied) {
          if (mounted) {
            setState(() {
              _cameraError =
                  'Camera access is needed to capture a challenge photo. You can still choose a photo from your library.';
            });
          }
          return;
        }
      }

      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) {
        await _setupCameraController(_cameras[_selectedCameraIndex]);
      } else {
        if (mounted) {
          setState(() {
            _cameraError = 'No camera was found on this device. Use the Photo Picker below instead.';
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _cameraError = 'Could not access the camera on this device. You can still choose a photo from your library.';
        });
      }
    }
  }

  Future<void> _setupCameraController(CameraDescription description) async {
    final prevController = _controller;
    final controller = CameraController(
      description,
      ResolutionPreset.high,
      enableAudio: false,
    );
    _controller = controller;

    if (prevController != null) {
      await prevController.dispose();
    }

    try {
      await controller.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
          _cameraError = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isCameraInitialized = false;
          _cameraError = 'Unable to start the camera preview. Try again or use the Photo Picker below.';
        });
      }
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Only one camera is available on this device'),
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }
    _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras.length;
    await _setupCameraController(_cameras[_selectedCameraIndex]);
  }

  Future<void> _takePicture() async {
    if (_isCapturing) return;
    HapticFeedback.mediumImpact();

    if (_controller != null && _controller!.value.isInitialized) {
      setState(() => _isCapturing = true);
      try {
        final XFile photo = await _controller!.takePicture();
        if (mounted) {
          final rawBytes = await photo.readAsBytes();
          final bytes = await ImageCompressor.compress(rawBytes);
          if (mounted) {
            context.push(
              '/preview?groupId=${widget.groupId}&challengeId=${widget.challengeId}&isReplace=${widget.isReplace}',
              extra: {
                'bytes': bytes,
                'name': photo.name,
                'path': photo.path,
              },
            );
          }
        }
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not capture photo. Please try again.'),
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isCapturing = false);
      }
    } else {
      // Fallback to picker
      _pickImage(ImageSource.camera);
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isCapturing) return;
    setState(() => _isCapturing = true);

    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );

      if (pickedFile != null && mounted) {
        final rawBytes = await pickedFile.readAsBytes();
        final bytes = await ImageCompressor.compress(rawBytes);
        if (mounted) {
          context.push(
            '/preview?groupId=${widget.groupId}&challengeId=${widget.challengeId}&isReplace=${widget.isReplace}',
            extra: {
              'bytes': bytes,
              'name': pickedFile.name,
              'path': pickedFile.path,
            },
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open that photo. Please choose a JPEG or PNG image.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isCapturing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppTheme.textPrimary, size: 28),
          tooltip: 'Close',
          onPressed: () => context.pop(),
        ),
        title: Text(
          widget.isReplace ? 'Replace Photo' : 'Daily Challenge',
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Camera Preview or Fallback
                      if (_isCameraInitialized &&
                          _controller != null &&
                          _controller!.value.isInitialized)
                        Center(
                          child: CameraPreview(_controller!),
                        )
                      else if (_cameraError != null)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.videocam_off_outlined,
                                  size: 64,
                                  color: AppTheme.coralColor,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _cameraError!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () => _pickImage(ImageSource.gallery),
                                  icon: const Icon(Icons.photo_library_outlined),
                                  label: const Text('Choose from Photo Picker'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryColor,
                                    foregroundColor: AppColors.buttonDarkText,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: _initCamera,
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Retry Camera'),
                                ),
                                if (!kIsWeb && _isPermanentlyDenied) ...[
                                  const SizedBox(height: 8),
                                  TextButton.icon(
                                    onPressed: openAppSettings,
                                    icon: const Icon(Icons.settings_outlined),
                                    label: const Text('Open App Settings'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        )
                      else
                        const Center(
                          child: CircularProgressIndicator(color: AppTheme.primaryColor),
                        ),

                      // Overlay loading spinner when capturing or picking
                      if (_isCapturing)
                        Container(
                          color: Colors.black54,
                          child: const Center(
                            child: CircularProgressIndicator(color: AppTheme.primaryColor),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            // Controls Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Gallery picker button
                  IconButton(
                    iconSize: 32,
                    icon: const Icon(Icons.photo_library_outlined, color: Colors.white),
                    tooltip: 'Choose photo from library',
                    onPressed: () => _pickImage(ImageSource.gallery),
                  ),

                  // Shutter button (NeonBorder + scaleXY press + mediumImpact haptic)
                  Semantics(
                    button: true,
                    label: 'Capture photo',
                    child: GestureDetector(
                      onTap: _takePicture,
                      child: SizedBox(
                        width: 78,
                        height: 78,
                        child: NeonBorder(
                          radius: 39,
                          borderWidth: 3,
                          duration: MotionTokens.neonCta,
                          glowOpacity: NeonTokens.buttonGlowOpacity,
                          fillColor: NeonTokens.background,
                          padding: const EdgeInsets.all(5),
                          child: Container(
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: NeonTokens.textPrimary,
                            ),
                          ),
                        ),
                      )
                          .animate(target: _isCapturing ? 1 : 0)
                          .scaleXY(
                            begin: 1.0,
                            end: 0.9,
                            duration: MotionTokens.fast,
                            curve: MotionTokens.standard,
                          ),
                    ),
                  ),

                  // Camera switch button
                  IconButton(
                    iconSize: 32,
                    icon: const Icon(Icons.flip_camera_ios_outlined, color: Colors.white),
                    tooltip: 'Switch camera',
                    onPressed: _flipCamera,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
