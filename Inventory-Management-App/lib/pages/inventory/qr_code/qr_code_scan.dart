import 'dart:convert';
import 'package:app_inventory/pages/inventory/qr_code/edit_qr_form.dart';
import 'package:app_inventory/providers/init_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:app_inventory/constants/const.dart';
import 'package:app_inventory/models/stock_item_model.dart';
import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:vibration/vibration.dart';

part 'qr_bottom_sheet.dart';

class QRCodeScanner extends ConsumerStatefulWidget {
  const QRCodeScanner({super.key});

  @override
  ConsumerState<QRCodeScanner> createState() => _QRCodeScannerState();
}

class _QRCodeScannerState extends ConsumerState<QRCodeScanner> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool qrFound = false;
  bool verificationInProgress = false;
  String qrData = "";

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  Future<void> fetchProductDetails() async {
  setState(() {
    verificationInProgress = true;
  });

  try {
    final inventoryItem = await getInventoryItemByQR(qrData);
    if (mounted) {
      if (inventoryItem != null) {
        showProductDetails(ref, context, inventoryItem, qrData);
      } else {
        showProductDetails(ref, context, null, qrData);
      }
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
    }
  } finally {
    setState(() {
      verificationInProgress = false;
    });
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Scanner', style: TextStyle(fontSize: 15)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              clipBehavior: Clip.hardEdge,
              margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: Colors.black,
              ),
              child: QRView(
                key: qrKey,
                onQRViewCreated: _onQRViewCreated,
              ),
            ),
          ),
          if (!qrFound)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 50),
              child: LinearProgressIndicator(),
            ),
          if (qrFound)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    await controller?.resumeCamera();
                    setState(() {
                      qrFound = false;
                    });
                  },
                  child: const Row(
                    children: <Widget>[
                      Icon(Icons.refresh_rounded),
                      SizedBox(width: 10),
                      Text(
                        "Retake",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed:
                      verificationInProgress ? null : fetchProductDetails,
                  child: Row(
                    children: [
                      const Icon(Icons.qr_code),
                      const SizedBox(width: 10),
                      Text(
                        verificationInProgress ? "Checking..." : "Check QR",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, letterSpacing: 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text(
              "Stop Scanning",
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
            ),
          ),
        ],
      ),
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) async {
      await controller.pauseCamera();
      if ((await Vibration.hasVibrator()) ?? false) {
        Vibration.vibrate();
      }
      setState(() {
        qrData = scanData.code ?? '';
        qrFound = true;
      });
    });
  }
}

Widget _buildInfoCard(BuildContext context,
    {required String title, required List<Widget> children}) {
  return Card(
    elevation: 4,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    ),
  );
}

Future<InventoryItem?> getInventoryItemByQR(String qrCode) async {
  final response = await http.get(
    Uri.parse('$baseUrl/inventory/qrcode/$qrCode/'),
    headers: {'Authorization': 'Bearer $bearerToken'},
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return InventoryItem.fromJson(data);
  } else {
    throw Exception('Invalid QR Code');
  }
}
