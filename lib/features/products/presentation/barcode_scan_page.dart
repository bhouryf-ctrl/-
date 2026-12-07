import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../l10n/gen/app_localizations.dart';

/// Garde un code EAN-8, UPC-A, EAN-13 ou GTIN-14 (chiffres seulement).
String? parseProductBarcode(String? raw) {
  final digits = (raw ?? '').replaceAll(RegExp(r'\D'), '');
  return const {8, 12, 13, 14}.contains(digits.length) ? digits : null;
}

/// Caméra plein écran qui renvoie le premier code-barres produit lu (F04).
class BarcodeScanPage extends StatefulWidget {
  const BarcodeScanPage({super.key});

  @override
  State<BarcodeScanPage> createState() => _BarcodeScanPageState();
}

class _BarcodeScanPageState extends State<BarcodeScanPage> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA, BarcodeFormat.upcE],
  );
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.scanBarcodeTitle)),
      body: Stack(children: [
        MobileScanner(
          controller: _controller,
          onDetect: (capture) {
            if (_done) return;
            for (final b in capture.barcodes) {
              final code = parseProductBarcode(b.rawValue);
              if (code != null) {
                _done = true;
                Navigator.of(context).pop(code);
                return;
              }
            }
          },
        ),
        // Cadre de visée.
        Center(
          child: Container(
            width: 280,
            height: 160,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white, width: 3),
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
      ]),
    );
  }
}
