import 'package:flutter/material.dart';
import 'dart:math';
import '../theme/app_theme.dart';
import '../widgets/custom_app_bar.dart';

// ── Data models ──────────────────────────────────────────────────────────────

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

// ── Screen ───────────────────────────────────────────────────────────────────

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
  StockItem? _currentItem;
  // Track which batch card is expanded (index), -1 = none
  int _expandedBatchIndex = -1;
  final TextEditingController _qtyController = TextEditingController();
  bool _isLoading = false;

  // Simulated lookup result (for UI demo)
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

  Future<void> _simulateLoading() async {
    setState(() => _isLoading = true);
    final random = Random();
    final delayMs = 100 + random.nextInt(2901); // 0.1s to 3s
    await Future.delayed(Duration(milliseconds: delayMs));
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _lookupBarcode(String value) async {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return;

    await _simulateLoading();

    final item = _demoData[trimmed];
    setState(() {
      _currentItem = item;
      _expandedBatchIndex = (item != null && item.batches.isNotEmpty) ? 0 : -1;
      if (item != null && item.batches.isNotEmpty) {
        _qtyController.text = item.batches[0].qty.toString();
      }
    });
  }

  void _closeBatchCard() {
    setState(() {
      _expandedBatchIndex = -1;
    });
  }

  void _onComplete() {
    if (_currentItem == null) return;

    // Step 1: Confirm Submit dialog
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
            onPressed: () => Navigator.of(ctx).pop(), // cancel
            child: const Text(
              'CANCEL',
              style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop(); // close confirm dialog
              await _simulateLoading();
              if (mounted) {
                _showSuccessDialog();   // Step 2: show SUCCESS
              }
            },
            child: const Text(
              'OK',
              style: TextStyle(color: AppColors.primaryBlue, fontWeight: FontWeight.bold),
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
              Navigator.of(context).pop(); // close dialog
              // Reset back to empty barcode — ready for next scan
              setState(() {
                _currentItem = null;
                _barcodeController.clear();
                _expandedBatchIndex = -1;
                _qtyController.clear();
              });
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

  Future<bool> _onWillPop() async {
    if (_currentItem == null) return true;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Incomplete'),
        content: const Text(
            'You have unsaved data , Quit now will discard all data. Click OK to quit.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('CANCEL', style: TextStyle(color: AppColors.primaryBlue)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('OK', style: TextStyle(color: AppColors.primaryBlue)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  void dispose() {
    _barcodeController.dispose();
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
        if (shouldPop && mounted) nav.pop();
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
                // ── Barcode field (Fixed at top) ───────────────────────────
                Container(
                  color: AppColors.lightGrey,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      const Text(
                        'Barcode/Item',
                        style: TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.qr_code_scanner, color: AppColors.textGrey, size: 22),
                      const SizedBox(width: 4),
                      Expanded(
                        child: TextField(
                          controller: _barcodeController,
                          onSubmitted: _lookupBarcode,
                          decoration: const InputDecoration(
                            isDense: true,
                            border: UnderlineInputBorder(
                              borderSide: BorderSide(color: AppColors.divider),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: AppColors.primaryBlue, width: 2),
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

                // ── Scrollable Content Area ────────────────────────────────
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        if (_currentItem != null) ...[
                          Container(
                            color: AppColors.lightGrey,
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                            child: Column(
                              children: [
                                _infoRow('Item', _currentItem!.itemCode),
                                const SizedBox(height: 4),
                                _infoRow('Description :', _currentItem!.description),
                                const SizedBox(height: 4),
                                _infoRow('Price', _currentItem!.price),
                                const SizedBox(height: 4),
                                _infoRow('Variants', _currentItem!.variants),
                                const SizedBox(height: 4),
                                _infoRow('Total QTY', _currentItem!.totalQty.toString(), bold: true),
                              ],
                            ),
                          ),
                          const Divider(height: 1, color: AppColors.divider),
                          // ── Batch card ────────────────────────────────────
                          if (_expandedBatchIndex >= 0 &&
                              _currentItem!.batches.isNotEmpty)
                            _BatchCard(
                              batch: _currentItem!.batches[_expandedBatchIndex],
                              qtyController: _qtyController,
                              onClose: _closeBatchCard,
                            ),
                        ],
                      ],
                    ),
                  ),
                ),

                // ── COMPLETE button (Fixed at bottom, moves with keyboard) ──
                if (_currentItem != null)
                  SafeArea(
                    top: false,
                    child: Container(
                      color: AppColors.primaryBlue, // Carry the color into the safe area
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _onComplete,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          elevation: 0, // Flat look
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
            if (_isLoading)
              Container(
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
              ),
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
  final VoidCallback onClose;

  const _BatchCard({
    required this.batch,
    required this.qtyController,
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
          // Close button row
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
                        child: Text('Batch ID', style: TextStyle(fontSize: 14))),
                    const Text(': ', style: TextStyle(fontSize: 14)),
                    Text(
                      batch.batchId,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const SizedBox(
                        width: 80,
                        child: Text('DOE', style: TextStyle(fontSize: 14))),
                    const Text(': ', style: TextStyle(fontSize: 14)),
                    Text(
                      batch.doe,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(
                        width: 80,
                        child: Text('QTY', style: TextStyle(fontSize: 14))),
                    const Text(': ', style: TextStyle(fontSize: 14)),
                    Expanded(
                      child: TextField(
                        controller: qtyController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          isDense: true,
                          border: UnderlineInputBorder(
                            borderSide: BorderSide(color: AppColors.divider),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide:
                                BorderSide(color: AppColors.primaryBlue, width: 2),
                          ),
                          contentPadding: EdgeInsets.symmetric(vertical: 4),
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
