import 'package:material_ui/material_ui.dart';

import '../../widgets/empty_state.dart';

/// Barcode scanning screen (camera + scanner wired in M4).
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan product')),
      body: const EmptyState(
        icon: Icons.qr_code_scanner,
        title: 'Scan a barcode',
        message: 'Camera scanning arrives in M4. You can still add products manually.',
      ),
    );
  }
}
