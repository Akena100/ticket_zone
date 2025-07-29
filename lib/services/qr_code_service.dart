import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:ui' as ui;
import 'package:uuid/uuid.dart';

class QRCodeService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Generate QR code data with encryption
  String generateQRData(
    String ticketId,
    String eventId,
    String userId,
    DateTime issuedAt,
  ) {
    final data = {
      'ticketId': ticketId,
      'eventId': eventId,
      'userId': userId,
      'issuedAt': issuedAt.toIso8601String(),
    };

    // Create a signature
    final signature = _generateSignature(data);
    data['signature'] = signature;

    return jsonEncode(data);
  }

  // Generate QR code widget
  Widget generateQRCode(String data, {double size = 200}) {
    return QrImageView(
      data: data,
      version: QrVersions.auto,
      size: size,
      backgroundColor: Colors.white,
    );
  }

  // Upload QR code image to Firebase Storage
  Future<String> uploadQRCode(String ticketId, String qrData) async {
    try {
      // Generate QR code image
      final qrPainter = QrPainter(
        data: qrData,
        version: QrVersions.auto,
        color: const Color(0xFF000000),
        emptyColor: const Color(0xFFFFFFFF),
      );

      // Convert to image
      final imageData = await _qrPainterToImageData(qrPainter);

      // Upload to Firebase Storage
      final ref = _storage.ref().child('qr_codes').child('$ticketId.png');
      await ref.putData(imageData);

      // Get download URL
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload QR code: $e');
    }
  }

  // Helper method to convert QrPainter to image data
  Future<Uint8List> _qrPainterToImageData(QrPainter painter) async {
    final size = 300.0; // QR code size in pixels
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Paint QR code
    painter.paint(canvas, Size(size, size));

    // Convert to image
    final image = await recorder.endRecording().toImage(
      size.toInt(),
      size.toInt(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    if (byteData == null) throw Exception('Failed to generate QR code image');
    return byteData.buffer.asUint8List();
  }

  // Validate QR code data
  bool validateQRCode(String qrData) {
    try {
      final data = jsonDecode(qrData) as Map<String, dynamic>;
      final signature = data.remove('signature');

      // Verify signature
      final calculatedSignature = _generateSignature(data);
      return signature == calculatedSignature;
    } catch (e) {
      return false;
    }
  }

  // Generate a signature for the QR code data
  String _generateSignature(Map<String, dynamic> data) {
    final key = Uuid().v4(); // Replace with a secure key
    final content = jsonEncode(data);
    final bytes = utf8.encode(content + key);
    return sha256.convert(bytes).toString();
  }

  // Extract ticket details from QR code
  Map<String, dynamic>? extractTicketDetails(String qrData) {
    try {
      final data = jsonDecode(qrData) as Map<String, dynamic>;
      if (!validateQRCode(qrData)) return null;

      return {
        'ticketId': data['ticketId'],
        'eventId': data['eventId'],
        'userId': data['userId'],
        'issuedAt': data['issuedAt'],
      };
    } catch (e) {
      return null;
    }
  }
}
