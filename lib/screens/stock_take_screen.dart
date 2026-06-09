import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../theme/app_theme.dart';
import '../widgets/custom_app_bar.dart';

class StockItem {
  final String itemCode;
  final String description;
  final String price;
  final String variants;
  int totalQty;
  final List<StockBatch> batches;

  StockItem({
    required this.itemCode,
    required this.description,
    required this.price,
    required this.variants,
    required this.totalQty,
    required this.batches,
  });
}

class StockBatch {
  final String batchId;
  final String doe;
  int qty;

  StockBatch({required this.batchId, required this.doe, required this.qty});
}

class StockTakeScreen extends StatefulWidget {
  final String storeId;
  final String userId;

  const StockTakeScreen({
    super.key,
    required this.storeId,
    required this.userId,
  });

  @override
  State<StockTakeScreen> createState() => _StockTakeScreenState();
}

class _StockTakeScreenState extends State<StockTakeScreen> {
  final TextEditingController _barcodeController = TextEditingController();
  Timer? _autoLookupTimer;
  bool _isLoading = false;
  String _lastSubmittedValue = '';

  static final Map<String, StockItem> _demoData = {
    '12345': StockItem(
      itemCode: '12345',
      description: '#EASYSURE HCG URINE CASSETTE 30S',
      price: '226.40/UNIT',
      variants: '',
      totalQty: 1,
      batches: [
        StockBatch(batchId: 'ES24067855A', doe: '2026-12-01', qty: 1),
      ],
    ),
    '57868': StockItem(
      itemCode: '57868',
      description: 'POTASSIUM PERMANGGANATE CRYSTAL BP 500G',
      price: '75.47/UNIT',
      variants: '',
      totalQty: 1,
      batches: [
        StockBatch(batchId: 'N/A', doe: '2030-01-01', qty: 1),
      ],
    ),
  };

  @override
  void initState() {
    super.initState();
  }

  Future<void> _simulateLoading() async {
    setState(() => _isLoading = true);
    final random = Random();
    final delayMs = 100 + random.nextInt(2901);
    await Future.delayed(Duration(milliseconds: delayMs));
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _lookupBarcode(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty || _isLoading || trimmed == _lastSubmittedValue) return;

    _autoLookupTimer?.cancel();
    _lastSubmittedValue = trimmed;

    await _simulateLoading();
    if (!mounted) return;

    final item = _demoData[trimmed];
    if (item == null) {
      _lastSubmittedValue = '';
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barcode not found')),
      );
      return;
    }

    final nav = Navigator.of(context);
    final shouldReset = await nav.push<bool>(
      MaterialPageRoute(
        builder: (_) => StockTakeItemScreen(
          storeId: widget.storeId,
          userId: widget.userId,
          item: item,
        ),
      ),
    );

    if (!mounted) return;
    _lastSubmittedValue = '';
    if (shouldReset ?? false) {
      _barcodeController.clear();
    }
  }

  void _scheduleAutoLookup(String value) {
    _autoLookupTimer?.cancel();
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      _lastSubmittedValue = '';
      return;
    }

    _autoLookupTimer = Timer(
      const Duration(milliseconds: 450),
      () => _lookupBarcode(trimmed),
    );
  }

  Future<void> _startBarcodeScan() async {
    if (_isLoading) return;

    final scannedValue = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => const _BarcodeScannerScreen(),
      ),
    );

    if (!mounted || scannedValue == null || scannedValue.isEmpty) return;

    _barcodeController.text = scannedValue;
    await _lookupBarcode(scannedValue);
  }

  @override
  void dispose() {
    _autoLookupTimer?.cancel();
    _barcodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        storeId: widget.storeId,
        userId: widget.userId,
        title: 'Stock Take',
        showBack: true,
      ),
      backgroundColor: AppColors.lightGrey,
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                color: AppColors.lightGrey,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _startBarcodeScan,
                      child: Row(
                        children: const [
                          Text(
                            'Barcode/Item',
                            style: TextStyle(
                              color: AppColors.textGrey,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.qr_code_scanner,
                            color: AppColors.textGrey,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _barcodeController,
                        textInputAction: TextInputAction.done,
                        onChanged: _scheduleAutoLookup,
                        onSubmitted: _lookupBarcode,
                        decoration: const InputDecoration(
                          hintText: 'Scan or type barcode',
                          isDense: true,
                          border: UnderlineInputBorder(
                            borderSide: BorderSide(color: AppColors.divider),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.primaryBlue,
                              width: 2,
                            ),
                          ),
                          contentPadding: EdgeInsets.symmetric(vertical: 6),
                        ),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.divider),
              const Expanded(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: Text(
                      'Type, paste, or scan a barcode to open the stock detail page automatically, or tap the label or scanner icon to use the camera.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_isLoading) const _LoadingOverlay(),
        ],
      ),
    );
  }
}

class StockTakeItemScreen extends StatefulWidget {
  final String storeId;
  final String userId;
  final StockItem item;

  const StockTakeItemScreen({
    super.key,
    required this.storeId,
    required this.userId,
    required this.item,
  });

  @override
  State<StockTakeItemScreen> createState() => _StockTakeItemScreenState();
}

class _StockTakeItemScreenState extends State<StockTakeItemScreen> {
  late final TextEditingController _qtyController;
  int _expandedBatchIndex = 0;
  bool _isLoading = false;
  bool _showQtyError = false;

  @override
  void initState() {
    super.initState();
    final qty = widget.item.batches.isNotEmpty ? widget.item.batches.first.qty : 0;
    _qtyController = TextEditingController(text: qty.toString());
  }

  Future<void> _simulateLoading() async {
    setState(() => _isLoading = true);
    final random = Random();
    final delayMs = 100 + random.nextInt(2901);
    await Future.delayed(Duration(milliseconds: delayMs));
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _closeBatchCard() {
    setState(() {
      _expandedBatchIndex = -1;
    });
  }

  bool _isQtyBlank() => _qtyController.text.trim().isEmpty;

  Future<bool> _onWillPop() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Incomplete'),
        content: const Text(
          'You have unsaved data , Quit now will discard all data. Click OK to quit.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'CANCEL',
              style: TextStyle(color: AppColors.primaryBlue),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'OK',
              style: TextStyle(color: AppColors.primaryBlue),
            ),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _onComplete() {
    if (_isQtyBlank()) {
      setState(() {
        _showQtyError = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('QTY cannot be blank')),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'Confirm Submit',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: const Text(
          'Are you sure you want to submit?',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'CANCEL',
              style: TextStyle(
                color: AppColors.primaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await _simulateLoading();
              if (mounted) {
                _showSuccessDialog();
              }
            },
            child: const Text(
              'OK',
              style: TextStyle(
                color: AppColors.primaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text(
          'SUCCESS',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: const Text(
          'The transaction has completed',
          style: TextStyle(fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(true);
            },
            child: const Text(
              'OK',
              style: TextStyle(
                color: AppColors.primaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        final shouldPop = await _onWillPop();
        if (shouldPop && mounted) {
          nav.pop(false);
        }
      },
      child: Scaffold(
        appBar: CustomAppBar(
          storeId: widget.storeId,
          userId: widget.userId,
          title: 'Stock Take',
          showBack: true,
        ),
        backgroundColor: AppColors.lightGrey,
        body: Stack(
          children: [
            Column(
              children: [
                Container(
                  color: AppColors.lightGrey,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    children: [
                      _infoRow('Item', widget.item.itemCode),
                      const SizedBox(height: 4),
                      _infoRow('Description :', widget.item.description),
                      const SizedBox(height: 4),
                      _infoRow('Price', widget.item.price),
                      const SizedBox(height: 4),
                      _infoRow('Variants', widget.item.variants),
                      const SizedBox(height: 4),
                      _infoRow(
                        'Total QTY',
                        widget.item.totalQty.toString(),
                        bold: true,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.divider),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        if (_expandedBatchIndex >= 0 &&
                            widget.item.batches.isNotEmpty)
                          _BatchCard(
                            batch: widget.item.batches[_expandedBatchIndex],
                            qtyController: _qtyController,
                            showError: _showQtyError,
                            onQtyChanged: (value) {
                              if (_showQtyError && value.trim().isNotEmpty) {
                                setState(() {
                                  _showQtyError = false;
                                });
                              }
                            },
                            onClose: _closeBatchCard,
                          ),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Container(
                    color: AppColors.primaryBlue,
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _onComplete,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        elevation: 0,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.zero,
                        ),
                      ),
                      child: const Text(
                        'COMPLETE',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_isLoading) const _LoadingOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value, {bool bold = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textGrey,
              fontSize: 14,
            ),
          ),
        ),
        const Text(': ', style: TextStyle(color: AppColors.textGrey, fontSize: 14)),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              color: AppColors.darkText,
              fontSize: 14,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}

class _BatchCard extends StatelessWidget {
  final StockBatch batch;
  final TextEditingController qtyController;
  final bool showError;
  final ValueChanged<String> onQtyChanged;
  final VoidCallback onClose;

  const _BatchCard({
    required this.batch,
    required this.qtyController,
    required this.showError,
    required this.onQtyChanged,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              onPressed: onClose,
              icon: const Icon(Icons.close, size: 20),
              padding: const EdgeInsets.all(4),
              constraints: const BoxConstraints(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SizedBox(
                      width: 80,
                      child: Text('Batch ID', style: TextStyle(fontSize: 14)),
                    ),
                    const Text(': ', style: TextStyle(fontSize: 14)),
                    Text(
                      batch.batchId,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const SizedBox(
                      width: 80,
                      child: Text('DOE', style: TextStyle(fontSize: 14)),
                    ),
                    const Text(': ', style: TextStyle(fontSize: 14)),
                    Text(
                      batch.doe,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 80,
                      child: Text('QTY', style: TextStyle(fontSize: 14)),
                    ),
                    const Text(': ', style: TextStyle(fontSize: 14)),
                    Expanded(
                      child: TextField(
                        controller: qtyController,
                        keyboardType: TextInputType.number,
                        onChanged: onQtyChanged,
                        decoration: InputDecoration(
                          isDense: true,
                          errorText: showError ? 'QTY is required' : null,
                          border: const UnderlineInputBorder(
                            borderSide: BorderSide(color: AppColors.divider),
                          ),
                          focusedBorder: const UnderlineInputBorder(
                            borderSide: BorderSide(
                              color: AppColors.primaryBlue,
                              width: 2,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 4),
                        ),
                        style: const TextStyle(fontSize: 14),
                      ),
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
}

class _LoadingOverlay extends StatelessWidget {
  const _LoadingOverlay();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.3),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(2),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppColors.primaryBlue,
                ),
              ),
              SizedBox(width: 24),
              Text(
                'Loading',
                style: TextStyle(
                  color: AppColors.textGrey,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarcodeScannerScreen extends StatefulWidget {
  const _BarcodeScannerScreen();

  @override
  State<_BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<_BarcodeScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _hasHandledScan = false;

  Future<void> _handleDetection(BarcodeCapture capture) async {
    if (_hasHandledScan) return;

    final rawValue = capture.barcodes.first.rawValue?.trim();
    if (rawValue == null || rawValue.isEmpty) return;

    _hasHandledScan = true;
    await _controller.stop();
    if (!mounted) return;
    Navigator.of(context).pop(rawValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
        title: const Text('Scan Barcode'),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _handleDetection,
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Point the camera at a barcode to scan',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 260,
              height: 180,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.white, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
