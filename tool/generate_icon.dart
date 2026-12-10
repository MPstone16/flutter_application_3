// Genera el ícono neobrutalista de la app (balón sobre césped, borde negro
// grueso y sombra dura) en assets/icon/.
//
//   dart run tool/generate_icon.dart
//   dart run flutter_launcher_icons
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

final ink = img.ColorRgba8(17, 17, 17, 255);
final yellow = img.ColorRgba8(255, 214, 10, 255);
final pitch = img.ColorRgba8(47, 214, 123, 255);
final pitchDark = img.ColorRgba8(27, 158, 85, 255);
final white = img.ColorRgba8(255, 255, 255, 255);

const size = 1024;

void main() {
  Directory('assets/icon').createSync(recursive: true);

  // Ícono clásico: fondo amarillo completo.
  final legacy = img.Image(width: size, height: size, numChannels: 4);
  img.fill(legacy, color: yellow);
  _drawEmblem(legacy, boxSize: 700);
  File('assets/icon/icon.png').writeAsBytesSync(img.encodePng(legacy));

  // Primer plano del ícono adaptativo: transparente y dentro de la zona segura.
  final fg = img.Image(width: size, height: size, numChannels: 4);
  img.fill(fg, color: img.ColorRgba8(0, 0, 0, 0));
  _drawEmblem(fg, boxSize: 560);
  File('assets/icon/icon_foreground.png').writeAsBytesSync(img.encodePng(fg));

  stdout.writeln('Íconos generados en assets/icon/');
}

void _drawEmblem(img.Image image, {required int boxSize}) {
  final border = (boxSize * 0.06).round();
  final shadow = (boxSize * 0.07).round();
  final x0 = (size - boxSize - shadow) ~/ 2;
  final y0 = x0;
  final x1 = x0 + boxSize;
  final y1 = y0 + boxSize;

  // Sombra dura.
  img.fillRect(
    image,
    x1: x0 + shadow,
    y1: y0 + shadow,
    x2: x1 + shadow,
    y2: y1 + shadow,
    color: ink,
  );
  // Caja con borde negro.
  img.fillRect(image, x1: x0, y1: y0, x2: x1, y2: y1, color: ink);
  img.fillRect(
    image,
    x1: x0 + border,
    y1: y0 + border,
    x2: x1 - border,
    y2: y1 - border,
    color: pitch,
  );
  // Franjas del césped.
  final inner = boxSize - border * 2;
  final stripe = inner ~/ 6;
  for (var i = 1; i < 6; i += 2) {
    img.fillRect(
      image,
      x1: x0 + border,
      y1: y0 + border + stripe * i,
      x2: x1 - border,
      y2: y0 + border + stripe * (i + 1),
      color: pitchDark,
    );
  }

  // Balón.
  final cx = (x0 + x1) ~/ 2;
  final cy = (y0 + y1) ~/ 2;
  final r = (boxSize * 0.32).round();
  img.fillCircle(image, x: cx + border, y: cy + border, radius: r, color: ink);
  img.fillCircle(image, x: cx, y: cy, radius: r, color: ink);
  img.fillCircle(image, x: cx, y: cy, radius: r - border, color: white);

  // Pentágono central y costuras.
  final pr = r * 0.38;
  final pent = <img.Point>[];
  for (var i = 0; i < 5; i++) {
    final a = -math.pi / 2 + i * 2 * math.pi / 5;
    pent.add(img.Point(cx + pr * math.cos(a), cy + pr * math.sin(a)));
  }
  img.fillPolygon(image, vertices: pent, color: ink);
  final seam = (border * 0.55).round();
  for (final p in pent) {
    final dx = p.x - cx;
    final dy = p.y - cy;
    final len = math.sqrt(dx * dx + dy * dy);
    final ex = cx + dx / len * (r - border);
    final ey = cy + dy / len * (r - border);
    img.drawLine(
      image,
      x1: p.x.round(),
      y1: p.y.round(),
      x2: ex.round(),
      y2: ey.round(),
      color: ink,
      thickness: seam,
    );
    // Parche negro en el borde del balón.
    img.fillCircle(
      image,
      x: ex.round(),
      y: ey.round(),
      radius: (r * 0.16).round(),
      color: ink,
    );
  }
  img.drawCircle(image, x: cx, y: cy, radius: r, color: ink);
}
