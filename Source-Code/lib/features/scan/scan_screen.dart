import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../data/repositories/product_repository.dart';
import '../../widgets/empty_state.dart';
import '../products/product_form_screen.dart';

/// Barcode scanning screen. On a successful scan it opens the product form
/// with the barcode pre-filled; manual entry is always available.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, required this.repository});

  final ProductRepository repository;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final MobileScannerController _controller = MobileScannerController();

  /// True while the form is open, so we do not open it twice for one barcode.
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openForm({String? barcode}) async {
    if (_handled) return;
    _handled = true;

    final bool? changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => ProductFormScreen(
          repository: widget.repository,
          initialBarcode: barcode,
        ),
      ),
    );

    if (!mounted) return;
    if (changed == true) {
      // Product saved: close the scanner and tell the shell to refresh.
      Navigator.of(context).pop(true);
      return;
    }
    _handled = false; // Form cancelled: keep scanning.
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final Barcode barcode in capture.barcodes) {
      final String? value = barcode.rawValue;
      if (value != null && value.isNotEmpty) {
        _openForm(barcode: value);
        return;
      }
    }
  }

  Future<void> _toggleTorch() async {
    try {
      await _controller.toggleTorch();
    } catch (_) {
      // Torch is not available on every device; ignore silently.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan product'),
        actions: <Widget>[
          IconButton(
            onPressed: _toggleTorch,
            tooltip: 'Toggle torch',
            icon: const Icon(Icons.flashlight_on_outlined),
          ),
        ],
      ),
      body: Stack(
        children: <Widget>[
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            placeholderBuilder: (_) =>
                const Center(child: CircularProgressIndicator()),
            errorBuilder: (BuildContext context, MobileScannerException error) {
              return EmptyState(
                icon: Icons.no_photography_outlined,
                title: 'Camera unavailable',
                message:
                    'The camera could not start on this device (${error.errorCode.name}).',
                action: FilledButton.icon(
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.keyboard),
                  label: const Text('Enter manually'),
                ),
              );
            },
          ),
          IgnorePointer(
            child: Center(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white70, width: 2),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 32,
            child: Column(
              children: <Widget>[
                const Text(
                  'Point the camera at a barcode',
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.keyboard),
                  label: const Text('Enter manually'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
