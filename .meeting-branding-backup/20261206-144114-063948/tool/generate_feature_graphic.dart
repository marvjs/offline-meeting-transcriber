import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Google Play feature graphic dimensions.
const int outputWidth = 1024;
const int outputHeight = 500;

/// Supersampling scale used for smooth programmatic artwork.
const int scale = 3;
const int canvasWidth = outputWidth * scale;
const int canvasHeight = outputHeight * scale;

/// Generates an opaque Google Play feature graphic for Contract Sign & Send.
///
/// Usage:
///
/// ```bash
/// dart run tool/generate_feature_graphic.dart
/// dart run tool/generate_feature_graphic.dart path/to/feature_graphic.png
/// ```
///
/// The output is always a 1024 x 500 RGB PNG without transparency.
void main(List<String> arguments) {
  final outputPath = arguments.isNotEmpty
      ? arguments.first
      : 'offline_meeting_transcriber_feature_graphic.png';

  final canvas = img.Image(
    width: canvasWidth,
    height: canvasHeight,
    numChannels: 3,
  );

  _drawBackground(canvas);
  _drawAmbientShapes(canvas);
  _drawDocumentScene(canvas);

  final output = img.copyResize(
    canvas,
    width: outputWidth,
    height: outputHeight,
    interpolation: img.Interpolation.average,
  );

  _drawWordmark(output);
  _drawValueProposition(output);

  final file = File(outputPath);
  file.parent.createSync(recursive: true);
  file.writeAsBytesSync(img.encodePng(output, level: 9));

  stdout.writeln(
    'Generated $outputPath '
    '(${outputWidth}x$outputHeight opaque PNG)',
  );
}

int _s(num value) => (value * scale).round();

void _drawBackground(img.Image image) {
  const topLeft = _Rgb(5, 53, 57);
  const middle = _Rgb(7, 95, 89);
  const bottomRight = _Rgb(8, 127, 115);

  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      final tx = x / math.max(1, image.width - 1);
      final ty = y / math.max(1, image.height - 1);
      final diagonal = ((tx * 0.62) + (ty * 0.38)).clamp(0.0, 1.0);

      final color = diagonal < 0.52
          ? _lerpRgb(topLeft, middle, diagonal / 0.52)
          : _lerpRgb(
              middle,
              bottomRight,
              (diagonal - 0.52) / 0.48,
            );

      image.setPixelRgba(x, y, color.r, color.g, color.b, 255);
    }
  }
}

void _drawAmbientShapes(img.Image image) {
  _fillCircle(
    image,
    _s(915),
    _s(75),
    _s(205),
    const _Rgb(39, 181, 166),
    alpha: 54,
  );

  _fillCircle(
    image,
    _s(820),
    _s(430),
    _s(245),
    const _Rgb(112, 225, 209),
    alpha: 35,
  );

  _fillCircle(
    image,
    _s(30),
    _s(470),
    _s(180),
    const _Rgb(4, 38, 42),
    alpha: 80,
  );

  _drawRoundedLine(
    image,
    _Point(_s(70), _s(90)),
    _Point(_s(395), _s(90)),
    color: const _Rgb(112, 225, 209),
    width: _s(5),
    alpha: 150,
  );
}

void _drawDocumentScene(img.Image image) {
  // Soft grounding shadow.
  _fillEllipse(
    image,
    centerX: _s(805),
    centerY: _s(427),
    radiusX: _s(178),
    radiusY: _s(26),
    color: const _Rgb(3, 36, 39),
    alpha: 95,
  );

  // Back document gives the illustration depth.
  _fillRoundedRect(
    image,
    left: _s(684),
    top: _s(82),
    right: _s(914),
    bottom: _s(406),
    radius: _s(26),
    color: const _Rgb(184, 241, 233),
  );

  // Main contract document.
  _fillRoundedRect(
    image,
    left: _s(624),
    top: _s(60),
    right: _s(871),
    bottom: _s(405),
    radius: _s(28),
    color: const _Rgb(255, 255, 255),
  );

  // Folded corner.
  _fillTriangle(
    image,
    _Point(_s(796), _s(60)),
    _Point(_s(871), _s(135)),
    _Point(_s(796), _s(135)),
    const _Rgb(210, 248, 243),
  );

  _drawPolyline(
    image,
    [
      _Point(_s(796), _s(60)),
      _Point(_s(796), _s(135)),
      _Point(_s(871), _s(135)),
    ],
    color: const _Rgb(8, 127, 115),
    width: _s(7),
  );

  // Contract heading and body lines.
  _drawRoundedLine(
    image,
    _Point(_s(670), _s(148)),
    _Point(_s(774), _s(148)),
    color: const _Rgb(8, 127, 115),
    width: _s(12),
  );

  for (final line in const [
    (186, 814),
    (217, 794),
    (248, 826),
  ]) {
    _drawRoundedLine(
      image,
      _Point(_s(670), _s(line.$1)),
      _Point(_s(line.$2), _s(line.$1)),
      color: const _Rgb(136, 174, 172),
      width: _s(7),
    );
  }

  // Completion check and badge.
  _fillCircle(
    image,
    _s(807),
    _s(296),
    _s(39),
    const _Rgb(8, 127, 115),
  );

  _drawPolyline(
    image,
    [
      _Point(_s(788), _s(296)),
      _Point(_s(802), _s(310)),
      _Point(_s(829), _s(278)),
    ],
    color: const _Rgb(255, 255, 255),
    width: _s(10),
  );

  // Signature stroke extends beyond the document to emphasize signing.
  final signature = <_Point>[];
  _appendCubic(
    signature,
    _Point(_s(565), _s(375)),
    _Point(_s(625), _s(270)),
    _Point(_s(664), _s(425)),
    _Point(_s(717), _s(342)),
  );
  _appendCubic(
    signature,
    _Point(_s(717), _s(342)),
    _Point(_s(769), _s(271)),
    _Point(_s(800), _s(414)),
    _Point(_s(852), _s(354)),
  );
  _appendQuadratic(
    signature,
    _Point(_s(852), _s(354)),
    _Point(_s(905), _s(318)),
    _Point(_s(954), _s(337)),
  );

  _drawPolyline(
    image,
    signature,
    color: const _Rgb(156, 242, 231),
    width: _s(19),
  );

  // Small motion/send accents.
  _drawRoundedLine(
    image,
    _Point(_s(914), _s(200)),
    _Point(_s(974), _s(200)),
    color: const _Rgb(156, 242, 231),
    width: _s(7),
    alpha: 190,
  );
  _drawRoundedLine(
    image,
    _Point(_s(928), _s(225)),
    _Point(_s(986), _s(225)),
    color: const _Rgb(156, 242, 231),
    width: _s(7),
    alpha: 135,
  );
}

void _drawWordmark(img.Image image) {
  img.drawString(
    image,
    'Zero Infra Starter',
    font: img.arial24,
    x: 72,
    y: 139,
    color: img.ColorRgb8(156, 242, 231),
  );
}

void _drawValueProposition(img.Image image) {
  img.drawString(
    image,
    'Sign. Send. Done.',
    font: img.arial48,
    x: 68,
    y: 190,
    color: img.ColorRgb8(255, 255, 255),
  );

  img.drawString(
    image,
    'Zero Cloud Cost Starter Kit Template.',
    font: img.arial24,
    x: 72,
    y: 264,
    color: img.ColorRgb8(210, 248, 243),
  );
}

void _fillRoundedRect(
  img.Image image, {
  required int left,
  required int top,
  required int right,
  required int bottom,
  required int radius,
  required _Rgb color,
  int alpha = 255,
}) {
  for (var y = top; y < bottom; y++) {
    for (var x = left; x < right; x++) {
      if (_insideRoundedRect(
        x,
        y,
        left,
        top,
        right,
        bottom,
        radius,
      )) {
        _blendPixel(image, x, y, color, alpha);
      }
    }
  }
}

bool _insideRoundedRect(
  int x,
  int y,
  int left,
  int top,
  int right,
  int bottom,
  int radius,
) {
  if (x >= left + radius && x < right - radius) return true;
  if (y >= top + radius && y < bottom - radius) return true;

  final cx = x < left + radius
      ? left + radius
      : right - radius - 1;
  final cy = y < top + radius
      ? top + radius
      : bottom - radius - 1;
  final dx = x - cx;
  final dy = y - cy;

  return dx * dx + dy * dy <= radius * radius;
}

void _fillCircle(
  img.Image image,
  int cx,
  int cy,
  int radius,
  _Rgb color, {
  int alpha = 255,
}) {
  final radiusSquared = radius * radius;

  for (var y = cy - radius; y <= cy + radius; y++) {
    if (y < 0 || y >= image.height) continue;

    for (var x = cx - radius; x <= cx + radius; x++) {
      if (x < 0 || x >= image.width) continue;

      final dx = x - cx;
      final dy = y - cy;

      if (dx * dx + dy * dy <= radiusSquared) {
        _blendPixel(image, x, y, color, alpha);
      }
    }
  }
}

void _fillEllipse(
  img.Image image, {
  required int centerX,
  required int centerY,
  required int radiusX,
  required int radiusY,
  required _Rgb color,
  int alpha = 255,
}) {
  final minX = math.max(0, centerX - radiusX);
  final maxX = math.min(image.width - 1, centerX + radiusX);
  final minY = math.max(0, centerY - radiusY);
  final maxY = math.min(image.height - 1, centerY + radiusY);

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      final dx = (x - centerX) / radiusX;
      final dy = (y - centerY) / radiusY;

      if ((dx * dx) + (dy * dy) <= 1) {
        _blendPixel(image, x, y, color, alpha);
      }
    }
  }
}

void _fillTriangle(
  img.Image image,
  _Point a,
  _Point b,
  _Point c,
  _Rgb color,
) {
  final minX = math.max(0, math.min(a.x, math.min(b.x, c.x)));
  final maxX = math.min(
    image.width - 1,
    math.max(a.x, math.max(b.x, c.x)),
  );
  final minY = math.max(0, math.min(a.y, math.min(b.y, c.y)));
  final maxY = math.min(
    image.height - 1,
    math.max(a.y, math.max(b.y, c.y)),
  );

  for (var y = minY; y <= maxY; y++) {
    for (var x = minX; x <= maxX; x++) {
      if (_pointInTriangle(_Point(x, y), a, b, c)) {
        image.setPixelRgba(x, y, color.r, color.g, color.b, 255);
      }
    }
  }
}

bool _pointInTriangle(_Point p, _Point a, _Point b, _Point c) {
  final d1 = _sign(p, a, b);
  final d2 = _sign(p, b, c);
  final d3 = _sign(p, c, a);
  final hasNegative = d1 < 0 || d2 < 0 || d3 < 0;
  final hasPositive = d1 > 0 || d2 > 0 || d3 > 0;
  return !(hasNegative && hasPositive);
}

int _sign(_Point p1, _Point p2, _Point p3) {
  return (p1.x - p3.x) * (p2.y - p3.y) -
      (p2.x - p3.x) * (p1.y - p3.y);
}

void _drawPolyline(
  img.Image image,
  List<_Point> points, {
  required _Rgb color,
  required int width,
  int alpha = 255,
}) {
  for (var i = 0; i < points.length - 1; i++) {
    _drawRoundedLine(
      image,
      points[i],
      points[i + 1],
      color: color,
      width: width,
      alpha: alpha,
    );
  }
}

void _drawRoundedLine(
  img.Image image,
  _Point start,
  _Point end, {
  required _Rgb color,
  required int width,
  int alpha = 255,
}) {
  final dx = end.x - start.x;
  final dy = end.y - start.y;
  final steps = math.max(dx.abs(), dy.abs());
  final radius = math.max(1, width ~/ 2);

  if (steps == 0) {
    _fillCircle(
      image,
      start.x,
      start.y,
      radius,
      color,
      alpha: alpha,
    );
    return;
  }

  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    final x = (start.x + dx * t).round();
    final y = (start.y + dy * t).round();

    _fillCircle(
      image,
      x,
      y,
      radius,
      color,
      alpha: alpha,
    );
  }
}

void _appendCubic(
  List<_Point> output,
  _Point p0,
  _Point p1,
  _Point p2,
  _Point p3,
) {
  const segments = 90;

  for (var i = output.isEmpty ? 0 : 1; i <= segments; i++) {
    final t = i / segments;
    final mt = 1 - t;

    output.add(
      _Point(
        (mt * mt * mt * p0.x +
                3 * mt * mt * t * p1.x +
                3 * mt * t * t * p2.x +
                t * t * t * p3.x)
            .round(),
        (mt * mt * mt * p0.y +
                3 * mt * mt * t * p1.y +
                3 * mt * t * t * p2.y +
                t * t * t * p3.y)
            .round(),
      ),
    );
  }
}

void _appendQuadratic(
  List<_Point> output,
  _Point p0,
  _Point p1,
  _Point p2,
) {
  const segments = 60;

  for (var i = 1; i <= segments; i++) {
    final t = i / segments;
    final mt = 1 - t;

    output.add(
      _Point(
        (mt * mt * p0.x + 2 * mt * t * p1.x + t * t * p2.x)
            .round(),
        (mt * mt * p0.y + 2 * mt * t * p1.y + t * t * p2.y)
            .round(),
      ),
    );
  }
}

void _blendPixel(
  img.Image image,
  int x,
  int y,
  _Rgb foreground,
  int alpha,
) {
  if (alpha >= 255) {
    image.setPixelRgba(
      x,
      y,
      foreground.r,
      foreground.g,
      foreground.b,
      255,
    );
    return;
  }

  final background = image.getPixel(x, y);
  final t = alpha / 255;

  image.setPixelRgba(
    x,
    y,
    _lerp(background.r.toInt(), foreground.r, t),
    _lerp(background.g.toInt(), foreground.g, t),
    _lerp(background.b.toInt(), foreground.b, t),
    255,
  );
}

_Rgb _lerpRgb(_Rgb a, _Rgb b, double t) {
  return _Rgb(
    _lerp(a.r, b.r, t),
    _lerp(a.g, b.g, t),
    _lerp(a.b, b.b, t),
  );
}

int _lerp(int a, int b, double t) => (a + (b - a) * t).round();

class _Point {
  const _Point(this.x, this.y);

  final int x;
  final int y;
}

class _Rgb {
  const _Rgb(this.r, this.g, this.b);

  final int r;
  final int g;
  final int b;
}
