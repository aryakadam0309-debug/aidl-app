import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Paints a smooth scalar/colour field over [size] using Gouraud-shaded
/// triangles on an [n]Ã—[n] grid. [colorAt] receives normalised data coords
/// (x right, y up) in [0,1].
void paintField(
  Canvas canvas,
  Size size,
  int n,
  Color Function(double x, double y) colorAt, {
  double opacity = 1,
}) {
  final count = n + 1;
  final positions = Float32List(count * count * 2);
  final colors = Int32List(count * count);
  for (var j = 0; j < count; j++) {
    for (var i = 0; i < count; i++) {
      final idx = j * count + i;
      final x = i / n, y = j / n;
      positions[idx * 2] = x * size.width;
      positions[idx * 2 + 1] = (1 - y) * size.height;
      final c = colorAt(x, y);
      colors[idx] = c.withValues(alpha: c.a * opacity).toARGB32();
    }
  }
  final indices = Uint16List(n * n * 6);
  var k = 0;
  for (var j = 0; j < n; j++) {
    for (var i = 0; i < n; i++) {
      final a = j * count + i, b = a + 1, c = a + count, d = c + 1;
      indices[k++] = a;
      indices[k++] = b;
      indices[k++] = c;
      indices[k++] = b;
      indices[k++] = d;
      indices[k++] = c;
    }
  }
  final v = ui.Vertices.raw(
    ui.VertexMode.triangles,
    positions,
    colors: colors,
    indices: indices,
  );
  canvas.drawVertices(v, BlendMode.dst, Paint());
}

/// Perceptual "magma"-like ramp for cost surfaces (0 = dark, 1 = bright).
Color magma(double t) {
  const stops = [
    Color(0xFF0B0724),
    Color(0xFF3B0F70),
    Color(0xFF8C2981),
    Color(0xFFDE4968),
    Color(0xFFFE9F6D),
    Color(0xFFFCFDBF),
  ];
  t = t.clamp(0.0, 1.0) * (stops.length - 1);
  final i = t.floor().clamp(0, stops.length - 2);
  return Color.lerp(stops[i], stops[i + 1], t - i)!;
}

/// Diverging blend between two class colours, dimmed for backgrounds.
Color classBlend(Color a, Color b, double p, {double strength = 0.55}) {
  final c = Color.lerp(a, b, p.clamp(0.0, 1.0))!;
  final confidence = (p - 0.5).abs() * 2;
  return Color.lerp(
    const Color(0xFF0F1424),
    c,
    strength * (0.35 + 0.65 * confidence),
  )!;
}
