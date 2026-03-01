import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';

// ─────────────────────────────────────────────
// Scanner Screen
// ─────────────────────────────────────────────
class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with TickerProviderStateMixin {
  bool _isScanning = false;
  bool _scanComplete = false;
  CameraController? _cameraController;
  List<CameraDescription>? _cameras;
  int _selectedCameraIndex = 0;
  late AnimationController _scanController;
  late AnimationController _pulseController;
  late Animation<double> _scanAnimation;
  late Animation<double> _pulseAnimation;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scanAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanController, curve: Curves.easeInOut),
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pulseController.repeat(reverse: true);
    _initializeCamera();
  }

  @override
  void dispose() {
    _scanController.dispose();
    _pulseController.dispose();
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _initializeCamera() async {
    try {
      // Request camera permission
      final cameraPermission = await Permission.camera.request();
      if (cameraPermission.isGranted) {
        // Get available cameras
        _cameras = await availableCameras();
        
        if (_cameras != null && _cameras!.isNotEmpty) {
          // Initialize first camera
          _cameraController = CameraController(
            _cameras![_selectedCameraIndex],
            ResolutionPreset.high,
            enableAudio: false,
          );
          
          await _cameraController!.initialize();
          if (mounted) {
            setState(() {});
          }
        }
      } else {
        _showPermissionDialog();
      }
    } catch (e) {
      print('Error initializing camera: $e');
      _showErrorDialog('Erreur caméra', 'Impossible d\'initialiser la caméra');
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Permission requise',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Cette application a besoin d\'accéder à votre caméra pour scanner les œuvres d\'art.',
          style: GoogleFonts.montserrat(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Annuler',
              style: GoogleFonts.montserrat(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text(
              'Paramètres',
              style: GoogleFonts.montserrat(color: AppColors.culturalHeritage),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          title,
          style: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
        ),
        content: Text(
          message,
          style: GoogleFonts.montserrat(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'OK',
              style: GoogleFonts.montserrat(color: AppColors.culturalHeritage),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Scanner',
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          if (_cameras != null && _cameras!.length > 1)
            IconButton(
              icon: const Icon(Icons.flip_camera_ios, color: Colors.white),
              onPressed: _switchCamera,
            ),
        ],
      ),
      body: Stack(
        children: [
          // Camera preview
          if (_cameraController != null && _cameraController!.value.isInitialized)
            SizedBox(
              width: double.infinity,
              height: double.infinity,
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _cameraController!.value.previewSize!.height,
                  height: _cameraController!.value.previewSize!.width,
                  child: CameraPreview(_cameraController!),
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              height: double.infinity,
              color: Colors.black87,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                      color: AppColors.culturalHeritage,
                      strokeWidth: 3,
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Initialisation de la caméra...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Scan overlay
          if (_cameraController != null && _cameraController!.value.isInitialized)
            CustomPaint(
              size: Size.infinite,
              painter: _ScanOverlayPainter(
                scanProgress: _scanAnimation.value,
                pulseScale: _pulseAnimation.value,
              ),
            ),

          // UI Controls
          if (_cameraController != null && _cameraController!.value.isInitialized)
            Positioned(
              bottom: 50,
              left: 20,
              right: 20,
              child: Column(
                children: [
                  // Status text
                  Text(
                    _scanComplete ? 'Scan Complete!' : 'Align artwork within frame',
                    style: GoogleFonts.montserrat(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _scanComplete 
                        ? 'Verifying authenticity on blockchain...'
                        : 'Hold steady and ensure good lighting',
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Control buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Gallery button
                      _ControlButton(
                        icon: Icons.photo_library_outlined,
                        label: 'Gallery',
                        onTap: _pickFromGallery,
                      ),

                      // Scan/Capture button
                      GestureDetector(
                        onTap: _captureAndScan,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: _isScanning ? Colors.red : AppColors.culturalHeritage,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: (_isScanning ? Colors.red : AppColors.culturalHeritage)
                                    .withValues(alpha: 0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: Icon(
                            _isScanning ? Icons.stop : Icons.camera_alt,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),

                      // Settings button
                      _ControlButton(
                        icon: Icons.settings_outlined,
                        label: 'Settings',
                        onTap: _openSettings,
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _switchCamera() async {
    if (_cameras != null && _cameras!.length > 1) {
      setState(() {
        _selectedCameraIndex = (_selectedCameraIndex + 1) % _cameras!.length;
      });
      await _initializeCamera();
    }
  }

  Future<void> _captureAndScan() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;

    setState(() {
      _isScanning = true;
      _scanController.repeat();
    });

    try {
      // Capture image
      final XFile? image = await _cameraController!.takePicture();
      
      if (image != null) {
        final imageBytes = await image.readAsBytes();
        // Simulate scan processing
        await Future.delayed(const Duration(seconds: 2));
        
        if (mounted) {
          setState(() {
            _scanComplete = true;
            _isScanning = false;
            _scanController.stop();
          });
          
          // Navigate to verification screen with captured image
          Future.delayed(const Duration(milliseconds: 1500), () {
            if (mounted) {
              Navigator.pushReplacementNamed(
                context,
                '/verification',
                arguments: {
                  'image_path': image.path,
                  'image_bytes': imageBytes,
                  'filename': image.name,
                },
              );
            }
          });
        }
      }
    } catch (e) {
      print('Error capturing image: $e');
      setState(() {
        _isScanning = false;
        _scanController.stop();
      });
      _showErrorDialog('Erreur de capture', 'Impossible de capturer l\'image');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        final imageBytes = await image.readAsBytes();
        // Navigate to verification screen with selected image
        Navigator.pushReplacementNamed(
          context,
          '/verification',
          arguments: {
            'image_path': image.path,
            'image_bytes': imageBytes,
            'filename': image.name,
          },
        );
      }
    } catch (e) {
      print('Error picking image: $e');
      _showErrorDialog('Erreur galerie', 'Impossible de sélectionner l\'image');
    }
  }

  void _openSettings() {
    // TODO: Implement settings
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Paramètres du scanner bientôt disponibles',
          style: GoogleFonts.montserrat(),
        ),
        backgroundColor: AppColors.culturalHeritage,
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Control Button Widget
// ─────────────────────────────────────────────
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.montserrat(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Scan Overlay Painter
// ─────────────────────────────────────────────
class _ScanOverlayPainter extends CustomPainter {
  final double scanProgress;
  final double pulseScale;

  _ScanOverlayPainter({
    required this.scanProgress,
    required this.pulseScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    // Draw dark overlay
    canvas.drawRect(Offset.zero & size, paint);

    // Create center scan area
    final scanAreaSize = size.width * 0.7;
    final scanArea = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: scanAreaSize,
      height: scanAreaSize,
    );

    // Clear scan area
    final clearPaint = Paint()
      ..color = Colors.transparent
      ..blendMode = BlendMode.clear;
    
    canvas.drawRect(scanArea, clearPaint);

    // Draw scan frame
    final framePaint = Paint()
      ..color = AppColors.culturalHeritage
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRect(scanArea, framePaint);

    // Draw corner brackets
    final cornerLength = 30.0;
    final cornerPaint = Paint()
      ..color = AppColors.culturalHeritage
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    // Top-left corner
    canvas.drawLine(
      scanArea.topLeft,
      scanArea.topLeft + Offset(cornerLength, 0),
      cornerPaint,
    );
    canvas.drawLine(
      scanArea.topLeft,
      scanArea.topLeft + Offset(0, cornerLength),
      cornerPaint,
    );

    // Top-right corner
    canvas.drawLine(
      scanArea.topRight,
      scanArea.topRight + Offset(-cornerLength, 0),
      cornerPaint,
    );
    canvas.drawLine(
      scanArea.topRight,
      scanArea.topRight + Offset(0, cornerLength),
      cornerPaint,
    );

    // Bottom-left corner
    canvas.drawLine(
      scanArea.bottomLeft,
      scanArea.bottomLeft + Offset(cornerLength, 0),
      cornerPaint,
    );
    canvas.drawLine(
      scanArea.bottomLeft,
      scanArea.bottomLeft + Offset(0, -cornerLength),
      cornerPaint,
    );

    // Bottom-right corner
    canvas.drawLine(
      scanArea.bottomRight,
      scanArea.bottomRight + Offset(-cornerLength, 0),
      cornerPaint,
    );
    canvas.drawLine(
      scanArea.bottomRight,
      scanArea.bottomRight + Offset(0, -cornerLength),
      cornerPaint,
    );

    // Draw scanning line
    if (scanProgress > 0) {
      final lineY = scanArea.top + (scanArea.height * scanProgress);
      final linePaint = Paint()
        ..color = AppColors.culturalHeritage
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      canvas.drawLine(
        Offset(scanArea.left, lineY),
        Offset(scanArea.right, lineY),
        linePaint,
      );

      // Add glow effect
      final glowPaint = Paint()
        ..color = AppColors.culturalHeritage.withValues(alpha: 0.3)
        ..strokeWidth = 8
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

      canvas.drawLine(
        Offset(scanArea.left, lineY),
        Offset(scanArea.right, lineY),
        glowPaint,
      );
    }

    // Draw pulse effect on corners
    final pulsePaint = Paint()
      ..color = AppColors.culturalHeritage.withValues(alpha: 0.3 * (2.0 - pulseScale))
      ..style = PaintingStyle.fill;

    final pulseRadius = 10.0 * pulseScale;
    canvas.drawCircle(scanArea.topLeft, pulseRadius, pulsePaint);
    canvas.drawCircle(scanArea.topRight, pulseRadius, pulsePaint);
    canvas.drawCircle(scanArea.bottomLeft, pulseRadius, pulsePaint);
    canvas.drawCircle(scanArea.bottomRight, pulseRadius, pulsePaint);
  }

  @override
  bool shouldRepaint(_ScanOverlayPainter oldDelegate) {
    return oldDelegate.scanProgress != scanProgress || 
           oldDelegate.pulseScale != pulseScale;
  }
}
