import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

const int outputSize = 1024;
const int scale = 4;
const int canvasSize = outputSize * scale;

void main(List<String> arguments) {
  final outputPath = arguments.isNotEmpty
      ? arguments.first
      : 'offline_meeting_transcriber_launcher.png';

  final image = img.Image(
    width: canvasSize,
    height: canvasSize,
    numChannels: 4,
  );

  // Transparent canvas. The icon itself fills the image safely while leaving
  // enough outer padding for Android adaptive launcher masks.
  img.fill(image, color: img.ColorRgba8(0, 0, 0, 0));

  _drawRoundedGradientRect(
    image,
    left: _s(72),
    top: _s(72),
    right: _s(952),
    bottom: _s(952),
    radius: _s(246),
    topLeft: const _Rgb(8, 127, 115),
    bottomRight: const _Rgb(7, 95, 89),
  );

  // Contract document.
  _fillRoundedRect(
    image,
    left: _s(290),
    top: _s(205),
    right: _s(734),
    bottom: _s(756),
    radius: _s(70),
    color: const _Rgb(255, 255, 255),
  );

  // Folded page corner. This is intentionally subtle so the mark remains
  // readable at small launcher-icon sizes.
  _fillTriangle(
    image,
    _Point(_s(620), _s(205)),
    _Point(_s(734), _s(319)),
    _Point(_s(620), _s(319)),
    const _Rgb(210, 248, 243),
  );
  _drawPolyline(
    image,
    [
      _Point(_s(620), _s(205)),
      _Point(_s(620), _s(319)),
      _Point(_s(734), _s(319)),
    ],
    color: const _Rgb(8, 127, 115),
    width: _s(16),
  );

  // Contract text lines.
  _drawRoundedLine(
    image,
    _Point(_s(370), _s(380)),
    _Point(_s(590), _s(380)),
    color: const _Rgb(8, 127, 115),
    width: _s(24),
  );
  _drawRoundedLine(
    image,
    _Point(_s(370), _s(448)),
    _Point(_s(555), _s(448)),
    color: const _Rgb(8, 127, 115),
    width: _s(24),
  );

  // Completion check.
  _drawPolyline(
    image,
    [
      _Point(_s(555), _s(565)),
      _Point(_s(613), _s(623)),
      _Point(_s(714), _s(505)),
    ],
    color: const _Rgb(8, 127, 115),
    width: _s(34),
  );

  // Signature stroke, matching the proportions of _SignatureStrokePainter.
  final signature = <_Point>[];
  _appendCubic(
    signature,
    _Point(_s(140), _s(786)),
    _Point(_s(224), _s(596)),
    _Point(_s(280), _s(870)),
    _Point(_s(354), _s(720)),
  );
  _appendCubic(
    signature,
    _Point(_s(354), _s(720)),
    _Point(_s(432), _s(590)),
    _Point(_s(472), _s(850)),
    _Point(_s(552), _s(746)),
  );
  _appendCubic(
    signature,
    _Point(_s(552), _s(746)),
    _Point(_s(632), _s(654)),
    _Point(_s(696), _s(805)),
    _Point(_s(762), _s(721)),
  );
  _appendQuadratic(
    signature,
    _Point(_s(762), _s(721)),
    _Point(_s(825), _s(671)),
    _Point(_s(890), _s(692)),
  );
  _drawPolyline(
    image,
    signature,
    color: const _Rgb(156, 242, 231),
    width: _s(48),
  );

  final resized = img.copyResize(
    image,
    width: outputSize,
    height: outputSize,
    interpolation: img.Interpolation.average,
  );

  File(outputPath).writeAsBytesSync(img.encodePng(resized, level: 9));
  stdout.writeln('Generated $outputPath (${outputSize}x$outputSize PNG)');
}

int _s(num value) => (value * scale).round();

void _drawRoundedGradientRect(
  img.Image image, {
  required int left,
  required int top,
  required int right,
  required int bottom,
  required int radius,
  required _Rgb topLeft,
  required _Rgb bottomRight,
}) {
  final width = right - left;
  final height = bottom - top;

  for (var y = top; y < bottom; y++) {
    for (var x = left; x < right; x++) {
      if (!_insideRoundedRect(x, y, left, top, right, bottom, radius)) {
        continue;
      }

      final tx = (x - left) / math.max(1, width - 1);
      final ty = (y - top) / math.max(1, height - 1);
      final t = ((tx + ty) / 2).clamp(0.0, 1.0);
      image.setPixelRgba(
        x,
        y,
        _lerp(topLeft.r, bottomRight.r, t),
        _lerp(topLeft.g, bottomRight.g, t),
        _lerp(topLeft.b, bottomRight.b, t),
        255,
      );
    }
  }
}

void _fillRoundedRect(
  img.Image image, {
  required int left,
  required int top,
  required int right,
  required int bottom,
  required int radius,
  required _Rgb color,
}) {
  for (var y = top; y < bottom; y++) {
    for (var x = left; x < right; x++) {
      if (_insideRoundedRect(x, y, left, top, right, bottom, radius)) {
        image.setPixelRgba(x, y, color.r, color.g, color.b, 255);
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

  final cx = x < left + radius ? left + radius : right - radius - 1;
  final cy = y < top + radius ? top + radius : bottom - radius - 1;
  final dx = x - cx;
  final dy = y - cy;
  return dx * dx + dy * dy <= radius * radius;
}

void _fillTriangle(
  img.Image image,
  _Point a,
  _Point b,
  _Point c,
  _Rgb color,
) {
  final minX = math.min(a.x, math.min(b.x, c.x));
  final maxX = math.max(a.x, math.max(b.x, c.x));
  final minY = math.min(a.y, math.min(b.y, c.y));
  final maxY = math.max(a.y, math.max(b.y, c.y));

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
}) {
  for (var i = 0; i < points.length - 1; i++) {
    _drawRoundedLine(
      image,
      points[i],
      points[i + 1],
      color: color,
      width: width,
    );
  }
}

void _drawRoundedLine(
  img.Image image,
  _Point start,
  _Point end, {
  required _Rgb color,
  required int width,
}) {
  final dx = end.x - start.x;
  final dy = end.y - start.y;
  final steps = math.max(dx.abs(), dy.abs());
  final radius = math.max(1, width ~/ 2);

  if (steps == 0) {
    _fillCircle(image, start.x, start.y, radius, color);
    return;
  }

  for (var i = 0; i <= steps; i++) {
    final t = i / steps;
    final x = (start.x + dx * t).round();
    final y = (start.y + dy * t).round();
    _fillCircle(image, x, y, radius, color);
  }
}

void _fillCircle(img.Image image, int cx, int cy, int radius, _Rgb color) {
  final radiusSquared = radius * radius;
  for (var y = cy - radius; y <= cy + radius; y++) {
    if (y < 0 || y >= image.height) continue;
    for (var x = cx - radius; x <= cx + radius; x++) {
      if (x < 0 || x >= image.width) continue;
      final dx = x - cx;
      final dy = y - cy;
      if (dx * dx + dy * dy <= radiusSquared) {
        image.setPixelRgba(x, y, color.r, color.g, color.b, 255);
      }
    }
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
        (mt * mt * p0.x + 2 * mt * t * p1.x + t * t * p2.x).round(),
        (mt * mt * p0.y + 2 * mt * t * p1.y + t * t * p2.y).round(),
      ),
    );
  }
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
