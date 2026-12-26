import 'package:barcode/barcode.dart';
import 'package:flutter/material.dart';
import '../domain/barcode_utils.dart';

class BarcodePreviewWidget extends StatelessWidget {
  const BarcodePreviewWidget({
    super.key,
    required this.data,
    required this.format,
    this.width = 220,
    this.height = 84,
  });

  final String data;
  final String format;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (data.trim().isEmpty) {
      return SizedBox(
        width: width,
        height: height,
        child: const Center(child: Text('Enter barcode value')),
      );
    }

    final encoder = BarcodeUtils.resolveBarcodeEncoder(format, data.trim());
    if (!encoder.isValid(data.trim())) {
      return SizedBox(
        width: width,
        height: height,
        child: const Center(
          child: Text('Invalid value for selected format', style: TextStyle(color: Colors.red)),
        ),
      );
    }

    final elements = encoder.make(
      data.trim(),
      width: width,
      height: height,
      drawText: format.toUpperCase() != 'QR',
      fontHeight: 11,
    );

    return CustomPaint(
      size: Size(width, height),
      painter: _BarcodePainter(elements),
    );
  }
}

class _BarcodePainter extends CustomPainter {
  _BarcodePainter(this.elements);

  final Iterable<BarcodeElement> elements;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final barPaint = Paint()..color = Colors.black;
    for (final el in elements) {
      if (el is BarcodeBar && el.black) {
        canvas.drawRect(Rect.fromLTWH(el.left, el.top, el.width, el.height), barPaint);
      } else if (el is BarcodeText) {
        final tp = TextPainter(
          text: TextSpan(
            text: el.text,
            style: TextStyle(color: Colors.black, fontSize: el.height * 0.85),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(el.left + (el.width - tp.width) / 2, el.top));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) => oldDelegate.elements != elements;
}
