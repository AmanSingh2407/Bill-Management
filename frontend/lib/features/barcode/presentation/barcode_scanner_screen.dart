import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/money_utils.dart';
import '../../business/presentation/business_controller.dart';
import '../../products/data/product_repository.dart';
import '../../products/domain/product_models.dart';
import '../../products/presentation/product_form_screen.dart';

class BarcodeScannerScreen extends ConsumerStatefulWidget {
  const BarcodeScannerScreen({super.key, this.returnOnScan = false});

  /// When true (invoked from Invoice creation), immediately pops with the found/created ProductModel.
  final bool returnOnScan;

  @override
  ConsumerState<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends ConsumerState<BarcodeScannerScreen> {
  late final MobileScannerController _scannerController;
  final _manualCtrl = TextEditingController();

  bool _torchOn = false;
  bool _processing = false;
  String? _lastScannedCode;
  DateTime? _lastScannedAt;
  String _statusText = 'Align barcode or QR code inside the frame';
  ProductModel? _foundProduct;
  String? _notFoundCode;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      formats: const [
        BarcodeFormat.ean13,
        BarcodeFormat.ean8,
        BarcodeFormat.upcA,
        BarcodeFormat.upcE,
        BarcodeFormat.code128,
        BarcodeFormat.code39,
        BarcodeFormat.itf,
        BarcodeFormat.qrCode,
      ],
      detectionSpeed: DetectionSpeed.normal,
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    _manualCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleBarcode(String rawCode) async {
    final code = rawCode.trim();
    if (code.isEmpty || _processing) return;

    final now = DateTime.now();
    if (_lastScannedCode == code &&
        _lastScannedAt != null &&
        now.difference(_lastScannedAt!).inMilliseconds < 2200) {
      return;
    }

    final bizId = ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;

    setState(() {
      _processing = true;
      _lastScannedCode = code;
      _lastScannedAt = now;
      _foundProduct = null;
      _notFoundCode = null;
      _statusText = 'Looking up $code...';
    });

    final product = await ref.read(productRepositoryProvider).lookupByBarcode(bizId, code);
    if (!mounted) return;

    if (product != null) {
      if (widget.returnOnScan) {
        Navigator.pop(context, product);
        return;
      }
      setState(() {
        _foundProduct = product;
        _statusText = 'Product found: ${product.name}';
        _processing = false;
      });
    } else {
      setState(() {
        _notFoundCode = code;
        _statusText = 'No product found for "$code"';
        _processing = false;
      });
    }
  }

  Future<void> _createFromScanned(String code) async {
    final created = await Navigator.push<ProductModel?>(
      context,
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(initialBarcode: code),
      ),
    );
    if (!mounted) return;
    if (created != null) {
      if (widget.returnOnScan) {
        Navigator.pop(context, created);
      } else {
        setState(() {
          _notFoundCode = null;
          _foundProduct = created;
          _statusText = 'Registered & cached: ${created.name}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Barcode & QR Scanner'),
        actions: [
          IconButton(
            tooltip: 'Toggle Torch',
            icon: Icon(_torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded),
            onPressed: () async {
              await _scannerController.toggleTorch();
              setState(() => _torchOn = !_torchOn);
            },
          ),
          IconButton(
            tooltip: 'Switch Camera',
            icon: const Icon(Icons.cameraswitch_outlined),
            onPressed: () => _scannerController.switchCamera(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _scannerController,
                  errorBuilder: (context, error, child) {
                    return Container(
                      color: AppColors.primaryNavy,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.videocam_off_outlined,
                              color: Colors.white, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            'Camera unavailable (${error.errorCode.name}).\nUse manual barcode entry below.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    );
                  },
                  onDetect: (capture) {
                    if (_foundProduct != null || _notFoundCode != null) return;
                    final first = capture.barcodes.firstOrNull?.rawValue;
                    if (first != null) {
                      _handleBarcode(first);
                    }
                  },
                ),
                IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 260,
                      height: 170,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _foundProduct != null
                              ? AppColors.successGreen
                              : Colors.white,
                          width: 2.5,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _statusText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: AppColors.surfaceWhite,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _manualCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Manual Barcode Input',
                          hintText: 'Enter EAN-13, Code 128, or QR value',
                        ),
                        onSubmitted: _handleBarcode,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(minimumSize: const Size(84, 48)),
                      onPressed: () => _handleBarcode(_manualCtrl.text),
                      child: const Text('Lookup'),
                    ),
                  ],
                ),
                if (_foundProduct != null) ...[
                  const SizedBox(height: 12),
                  Card(
                    color: AppColors.successGreen.withValues(alpha: 0.06),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              color: AppColors.successGreen),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_foundProduct!.name,
                                    style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text(
                                  '${MoneyUtils.formatPaise(_foundProduct!.sellingPricePaise)} • GST ${(_foundProduct!.gstRateBps / 100).toStringAsFixed(0)}%',
                                  style: const TextStyle(fontSize: 12.5),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.push('/products/${_foundProduct!.id}'),
                            child: const Text('Details'),
                          ),
                          TextButton(
                            onPressed: () => setState(() {
                              _foundProduct = null;
                              _statusText = 'Align barcode or QR code inside the frame';
                            }),
                            child: const Text('Scan Next'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (_notFoundCode != null) ...[
                  const SizedBox(height: 12),
                  Card(
                    color: AppColors.warningOrange.withValues(alpha: 0.08),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.help_outline_rounded,
                              color: AppColors.warningOrange),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Barcode "$_notFoundCode" is not in your catalog.',
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(minimumSize: const Size(120, 40)),
                            onPressed: () => _createFromScanned(_notFoundCode!),
                            child: const Text('Create Product'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
