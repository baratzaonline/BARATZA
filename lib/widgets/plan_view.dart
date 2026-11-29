import 'package:flutter/material.dart';

import '../data/crops.dart';
import '../engine/layout_engine.dart';
import '../l10n/strings.dart';

/// Dibujo esquemático de la huerta vista desde arriba (norte arriba).
/// Cada planta se dibuja con el icono (emoji) de su cultivo.
class PlanView extends StatelessWidget {
  const PlanView({
    super.key,
    required this.dims,
    required this.result,
    this.spacing = const {},
    this.onCropTap,
  });

  final GardenDims dims;
  final PlanResult result;

  /// Marcos de plantación elegidos (si no, se usa el recomendado).
  final Map<String, List<int>> spacing;
  final void Function(String cropId)? onCropTap;

  @override
  Widget build(BuildContext context) {
    if (!dims.valid) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(S.t('invalid_dims'),
            style: TextStyle(color: Theme.of(context).colorScheme.error)),
      );
    }
    return AspectRatio(
      aspectRatio: dims.lengthM / dims.widthM,
      child: LayoutBuilder(builder: (context, c) {
        final scale = c.maxWidth / dims.lengthM;
        return GestureDetector(
          onTapUp: (d) {
            final id =
                _cropAt(d.localPosition.dx / scale, d.localPosition.dy / scale);
            if (id != null) onCropTap?.call(id);
          },
          child: CustomPaint(
            size: Size(c.maxWidth, c.maxHeight),
            painter: _PlanPainter(dims, result, spacing, S.lang),
          ),
        );
      }),
    );
  }

  /// Cultivo en el punto (x, y) en metros desde la esquina noroeste.
  String? _cropAt(double x, double y) {
    final bedW = dims.bedWidthM;
    final step = bedW + dims.pathWidthM;
    final bed = (y / step).floor();
    if (bed < 0 || bed >= dims.beds) return null;
    if (y - bed * step > bedW) return null; // pasillo
    for (final s in result.segments) {
      if (s.bed == bed && x >= s.startM && x <= s.startM + s.lengthM) {
        return s.cropId;
      }
    }
    return null;
  }
}

class _PlanPainter extends CustomPainter {
  _PlanPainter(this.dims, this.result, this.spacing, this.lang);

  final GardenDims dims;
  final PlanResult result;
  final Map<String, List<int>> spacing;
  final String lang;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / dims.lengthM;
    final bedW = dims.bedWidthM;
    final step = bedW + dims.pathWidthM;

    // Fondo = pasillos.
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFD7CCC8),
    );

    final soil = Paint()..color = const Color(0xFF795548);
    final border = Paint()
      ..color = const Color(0xFF4E342E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var b = 0; b < dims.beds; b++) {
      final r = Rect.fromLTWH(0, b * step * scale, size.width, bedW * scale);
      canvas.drawRect(r, soil);
      canvas.drawRect(r, border);
    }

    // Un TextPainter por tamaño de icono y cultivo, reutilizado para todas
    // las plantas (así dibujar cientos de plantas es barato).
    final iconCache = <String, TextPainter>{};

    for (final s in result.segments) {
      final crop = cropById(s.cropId);
      if (crop == null) continue;
      final sp = Spacing.of(crop, spacing);
      final top = s.bed * step * scale;
      final rect = Rect.fromLTWH(
          s.startM * scale, top, s.lengthM * scale, bedW * scale);
      final base = Color(crop.color);
      canvas.drawRect(rect.deflate(0.5), Paint()..color = base.withAlpha(120));

      // Plantas en una cuadrícula.
      final int rows = ((bedW * 100) / sp.rowCm).floor().clamp(1, 12).toInt();
      final int cols = (s.plants / rows).ceil().clamp(1, 400).toInt();
      final cellW = rect.width / cols;
      final cellH = rect.height / rows;
      final iconSize = (cellW < cellH ? cellW : cellH) * 0.9;

      if (iconSize >= 9) {
        final fs = iconSize > 30 ? 30.0 : iconSize;
        final key = '${crop.id}@${fs.toStringAsFixed(1)}';
        final tp = iconCache.putIfAbsent(
          key,
          () => TextPainter(
            text: TextSpan(text: crop.emoji, style: TextStyle(fontSize: fs)),
            textDirection: TextDirection.ltr,
          )..layout(),
        );
        var n = 0;
        for (var c = 0; c < cols && n < s.plants; c++) {
          for (var r = 0; r < rows && n < s.plants; r++, n++) {
            final cx = rect.left + (c + 0.5) * cellW;
            final cy = rect.top + (r + 0.5) * cellH;
            tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
          }
        }
      } else {
        // Demasiado pequeño para un icono: puntos de color.
        final dot = Paint()..color = base;
        final dotR = (iconSize / 2).clamp(0.8, 4.0).toDouble();
        var n = 0;
        for (var c = 0; c < cols && n < s.plants; c++) {
          for (var r = 0; r < rows && n < s.plants; r++, n++) {
            final cx = rect.left + (c + 0.5) * cellW;
            final cy = rect.top + (r + 0.5) * cellH;
            canvas.drawCircle(Offset(cx, cy), dotR, dot);
          }
        }
      }

      // Etiqueta si cabe.
      final label = TextPainter(
        text: TextSpan(
          text: crop.name(lang),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            shadows: [Shadow(blurRadius: 3, color: Colors.black)],
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      if (iconSize < 18 &&
          label.width + 6 < rect.width &&
          label.height + 2 < rect.height) {
        label.paint(canvas, Offset(rect.left + 4, rect.top + 2));
      }
    }

    // Número de fila (1 = norte) abajo a la izquierda de cada cama.
    for (var b = 0; b < dims.beds; b++) {
      final n = TextPainter(
        text: TextSpan(
          text: '${b + 1}',
          style: const TextStyle(
              color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final bottom = b * step * scale + bedW * scale;
      final box = Rect.fromLTWH(2, bottom - n.height - 4, n.width + 6, n.height + 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(3)),
        Paint()..color = Colors.black54,
      );
      n.paint(canvas, Offset(5, bottom - n.height - 3));
    }

    // Norte.
    final north = TextPainter(
      text: TextSpan(
        text: '${S.t('north')} ↑',
        style: const TextStyle(
            color: Colors.black87, fontSize: 12, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.drawRect(
      Rect.fromLTWH(size.width - north.width - 10, 2, north.width + 8,
          north.height + 2),
      Paint()..color = Colors.white.withAlpha(200),
    );
    north.paint(canvas, Offset(size.width - north.width - 6, 3));
  }

  @override
  bool shouldRepaint(covariant _PlanPainter old) =>
      old.result != result ||
      old.dims != dims ||
      old.lang != lang ||
      old.spacing != spacing;
}
