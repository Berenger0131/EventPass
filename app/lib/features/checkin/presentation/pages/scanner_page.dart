import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import '../bloc/checkin_bloc.dart';
import '../bloc/checkin_event.dart';
import '../bloc/checkin_state.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final MobileScannerController _cameraController = MobileScannerController();
  bool _isProcessingCode = false;

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessingCode) return;
    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      final code = barcode.rawValue;
      if (code != null && code.isNotEmpty) {
        _isProcessingCode = true;
        context.read<CheckInBloc>().add(CheckInScanSubmitted(code));
        break;
      }
    }
  }

  void _showManualInputDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tester un Billet (Code ou QR)'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Collez le code du billet (EP-...) ou le code QR',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = controller.text.trim();
              Navigator.of(ctx).pop();
              if (text.isNotEmpty) {
                _isProcessingCode = true;
                context.read<CheckInBloc>().add(CheckInScanSubmitted(text));
              }
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
  }

  void _showResultSheet(BuildContext context,
      {required bool isSuccess,
      required String title,
      required String message,
      String? ticketNumber,
      bool isOffline = false}) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final color =
            isSuccess ? (isOffline ? Colors.orange : Colors.green) : Colors.red;
        final icon = isSuccess
            ? (isOffline
                ? Icons.offline_pin_rounded
                : Icons.check_circle_rounded)
            : Icons.cancel_rounded;

        return SafeArea(
          top: false,
          child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 34),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: color),
              ),
              if (ticketNumber != null && ticketNumber.isNotEmpty) ...[
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    ticketNumber,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _isProcessingCode = false;
                  context
                      .read<CheckInBloc>()
                      .add(const CheckInResetScanState());
                },
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Scanner le billet suivant',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      );
    },
  );
  }

  Future<void> _scanQrImageFromGallery() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 100,
      );
      if (picked == null) return;

      final capture = await _cameraController.analyzeImage(picked.path);
      final rawValue = capture != null && capture.barcodes.isNotEmpty
          ? capture.barcodes.first.rawValue
          : null;
      if (rawValue == null || rawValue.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Aucun QR code détecté dans cette image.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      _isProcessingCode = true;
      if (!mounted) return;
      context.read<CheckInBloc>().add(CheckInScanSubmitted(rawValue));
    } on UnsupportedError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('L’analyse d’image n’est pas disponible sur Chrome. Utilisez le scanner caméra ou la saisie.'),
          backgroundColor: Colors.orange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Impossible d’analyser l’image: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CheckInBloc, CheckInState>(
      listener: (context, state) {
        if (state is CheckInScanSuccess) {
          _showResultSheet(
            context,
            isSuccess: true,
            title: state.result.isOffline
                ? 'Entrée Hors-Ligne Validée'
                : 'Entrée Validée !',
            message: state.result.message,
            ticketNumber: state.result.ticketNumber,
            isOffline: state.result.isOffline,
          );
        } else if (state is CheckInScanError) {
          _showResultSheet(
            context,
            isSuccess: false,
            title: 'Accès Refusé',
            message: state.message,
          );
        }
      },
      builder: (context, state) {
        final isOffline = state.isOfflineMode;
        final pendingCount = state.pendingOutboxCount;

        return Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black87,
            foregroundColor: Colors.white,
            title: const Text('Contrôle d\'accès'),
            actions: [
              // Offline mode toggle
              Row(
                children: [
                  Icon(
                    isOffline ? Icons.wifi_off_rounded : Icons.wifi_rounded,
                    size: 18,
                    color: isOffline ? Colors.orange : Colors.green,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isOffline ? 'Hors-ligne' : 'En ligne',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isOffline ? Colors.orange : Colors.green,
                    ),
                  ),
                  Switch(
                    value: isOffline,
                    activeColor: Colors.orange,
                    onChanged: (val) {
                      context
                          .read<CheckInBloc>()
                          .add(CheckInOfflineModeToggled(val));
                    },
                  ),
                ],
              ),
              IconButton(
                icon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  child: const Icon(Icons.outbox_rounded),
                ),
                tooltip: 'Historique & Outbox',
                onPressed: () => context.push('/scanner/outbox'),
              ),
              IconButton(
                icon: const Icon(Icons.edit_note_rounded),
                tooltip: 'Saisie manuelle',
                onPressed: _showManualInputDialog,
              ),
              IconButton(
                icon: const Icon(Icons.photo_library_rounded),
                tooltip: 'Analyser une image QR',
                onPressed: _scanQrImageFromGallery,
              ),
            ],
          ),
          body: Stack(
            children: [
              // Camera Live Feed
              MobileScanner(
                controller: _cameraController,
                onDetect: _onDetect,
                errorBuilder: (context, error, child) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.videocam_off_rounded,
                              size: 64, color: Colors.white54),
                          const SizedBox(height: 16),
                          const Text(
                            'Caméra indisponible ou permission non accordée.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Vous pouvez tester le scanner en saisie manuelle avec le bouton en haut à droite.',
                            textAlign: TextAlign.center,
                            style:
                                TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: _showManualInputDialog,
                            icon: const Icon(Icons.edit_note_rounded),
                            label: const Text('Saisie manuelle / Test'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // Scanner Viewfinder Overlay
              Center(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color:
                          isOffline ? Colors.orange : const Color(0xFF6C63FF),
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),

              // Top banner: Outbox pending count badge
              if (pendingCount > 0)
                Positioned(
                  top: 16,
                  left: 20,
                  right: 20,
                  child: InkWell(
                    onTap: () => context.push('/scanner/outbox'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade900.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(color: Colors.black26, blurRadius: 8)
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.outbox_rounded,
                              color: Colors.white, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '$pendingCount scan(s) en attente dans l\'Outbox',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13),
                            ),
                          ),
                          const Text(
                            'Synchroniser >',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Bottom control bar
              Positioned(
                bottom: 30,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Alignez le QR code dans le cadre',
                        style: TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filled(
                          onPressed: () => _cameraController.toggleTorch(),
                          icon: const Icon(Icons.flash_on_rounded),
                          style: IconButton.styleFrom(
                              backgroundColor: Colors.white24,
                              foregroundColor: Colors.white),
                        ),
                        const SizedBox(width: 24),
                        IconButton.filled(
                          onPressed: () => _cameraController.switchCamera(),
                          icon: const Icon(Icons.cameraswitch_rounded),
                          style: IconButton.styleFrom(
                              backgroundColor: Colors.white24,
                              foregroundColor: Colors.white),
                        ),
                        const SizedBox(width: 24),
                        IconButton.filled(
                          onPressed: () => context.push('/scanner/outbox'),
                          icon: const Icon(Icons.cloud_sync_rounded),
                          tooltip: 'Boîte d\'envoi Outbox',
                          style: IconButton.styleFrom(
                              backgroundColor: Colors.white24,
                              foregroundColor: Colors.white),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Loading indicator when processing
              if (state is CheckInProcessing)
                Container(
                  color: Colors.black54,
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
