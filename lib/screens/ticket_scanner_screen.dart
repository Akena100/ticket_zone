import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:ticket_zone/services/qr_code_service.dart';
import 'package:ticket_zone/services/ticket_service.dart';

class TicketScannerScreen extends StatefulWidget {
  final String eventId;

  const TicketScannerScreen({super.key, required this.eventId});

  @override
  State<TicketScannerScreen> createState() => _TicketScannerScreenState();
}

class _TicketScannerScreenState extends State<TicketScannerScreen> {
  final QRCodeService _qrService = QRCodeService();
  final TicketService _ticketService = TicketService();
  bool _isProcessing = false;
  MobileScannerController controller = MobileScannerController();
  CameraFacing _cameraFacing = CameraFacing.back;
  bool _torchOn = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Tickets'),
        backgroundColor: Colors.deepPurple,
        actions: [
          IconButton(
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            onPressed: () {
              setState(() {
                _torchOn = !_torchOn;
              });
              controller.toggleTorch();
            },
          ),
          IconButton(
            icon: Icon(
              _cameraFacing == CameraFacing.front
                  ? Icons.camera_front
                  : Icons.camera_rear,
            ),
            onPressed: () {
              setState(() {
                _cameraFacing =
                    _cameraFacing == CameraFacing.back
                        ? CameraFacing.front
                        : CameraFacing.back;
              });
              controller.switchCamera();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(controller: controller, onDetect: _onDetect),
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    setState(() => _isProcessing = true);

    try {
      final String qrData = barcodes.first.rawValue ?? '';

      // Extract ticket details
      final details = _qrService.extractTicketDetails(qrData);
      if (details == null) {
        _showResult(false, 'Invalid QR Code');
        return;
      }

      // Verify event ID
      if (details['eventId'] != widget.eventId) {
        _showResult(false, 'Ticket is for a different event');
        return;
      }

      // Validate and use the ticket
      final bool isValid = await _ticketService.validateAndUseTicket(qrData);

      if (!mounted) return;

      if (isValid) {
        _showResult(true, 'Valid Ticket');
      } else {
        _showResult(false, 'Invalid or Already Used Ticket');
      }
    } catch (e) {
      if (!mounted) return;
      _showResult(false, 'Error processing ticket');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _showResult(bool isValid, String message) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            icon: Icon(
              isValid ? Icons.check_circle : Icons.error,
              color: isValid ? Colors.green : Colors.red,
              size: 48,
            ),
            title: Text(message),
            content: Text(
              isValid
                  ? 'Ticket has been successfully validated.'
                  : 'This ticket cannot be validated.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
