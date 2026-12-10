import 'dart:io';

import 'package:image/image.dart' as img;

const _launcherIconPath = 'assets/launcher/app_icon.png';
const _outputDirectoryPath = 'assets/splash';

const _darkText = _Rgba(16, 42, 43, 255);
const _lightText = _Rgba(255, 255, 255, 255);
const _darkAccent = _Rgba(8, 127, 115, 255);
const _lightAccent = _Rgba(112, 225, 209, 255);

void main(List<String> arguments) {
  final launcherIconPath =
      arguments.isNotEmpty ? arguments.first : _launcherIconPath;
  final outputDirectoryPath =
      arguments.length > 1 ? arguments[1] : _outputDirectoryPath;

  final launcherIconFile = File(launcherIconPath);
  if (!launcherIconFile.existsSync()) {
    stderr.writeln('Launcher icon not found: $launcherIconPath');
    stderr.writeln(
      'Generate it first, or pass its path as the first argument.',
    );
    exitCode = 1;
    return;
  }

  final launcherIcon = img.decodeImage(
    launcherIconFile.readAsBytesSync(),
  );
  if (launcherIcon == null) {
    stderr.writeln('Could not decode launcher icon: $launcherIconPath');
    exitCode = 1;
    return;
  }

  final outputDirectory = Directory(outputDirectoryPath)
    ..createSync(recursive: true);

  _writeRegularSplash(
    launcherIcon: launcherIcon,
    outputPath: '${outputDirectory.path}/splash_logo_light.png',
    tone: _SplashTone.light,
  );
  _writeRegularSplash(
    launcherIcon: launcherIcon,
    outputPath: '${outputDirectory.path}/splash_logo_dark.png',
    tone: _SplashTone.dark,
  );

  _writeAndroid12Icon(
    launcherIcon: launcherIcon,
    outputPath:
        '${outputDirectory.path}/splash_icon_android12_light.png',
  );
  _writeAndroid12Icon(
    launcherIcon: launcherIcon,
    outputPath:
        '${outputDirectory.path}/splash_icon_android12_dark.png',
  );

  _writeBranding(
    outputPath: '${outputDirectory.path}/splash_branding_light.png',
    tone: _SplashTone.light,
  );
  _writeBranding(
    outputPath: '${outputDirectory.path}/splash_branding_dark.png',
    tone: _SplashTone.dark,
  );

  stdout.writeln('Generated splash artwork in ${outputDirectory.path}:');
  for (final file in outputDirectory.listSync().whereType<File>()) {
    if (file.path.endsWith('.png')) {
      stdout.writeln('  ${file.path}');
    }
  }
}

void _writeRegularSplash({
  required img.Image launcherIcon,
  required String outputPath,
  required _SplashTone tone,
}) {
  final canvas = _transparentImage(width: 1200, height: 1200);

  final icon = img.copyResize(
    launcherIcon,
    width: 560,
    height: 560,
    interpolation: img.Interpolation.average,
  );

  img.compositeImage(
    canvas,
    icon,
    dstX: (canvas.width - icon.width) ~/ 2,
    dstY: 105,
  );

  final wordmark = _buildWordmark(
    tone: tone,
    font: img.arial48,
    scale: 2,
  );

  img.compositeImage(
    canvas,
    wordmark,
    dstX: (canvas.width - wordmark.width) ~/ 2,
    dstY: 780,
  );

  _writePng(canvas, outputPath);
}

void _writeAndroid12Icon({
  required img.Image launcherIcon,
  required String outputPath,
}) {
  final canvas = _transparentImage(width: 1152, height: 1152);

  // Android 12 can mask the centered artwork. The visible icon is kept
  // within a conservative 720 x 720 safe area.
  final icon = img.copyResize(
    launcherIcon,
    width: 720,
    height: 720,
    interpolation: img.Interpolation.average,
  );

  img.compositeImage(
    canvas,
    icon,
    dstX: (canvas.width - icon.width) ~/ 2,
    dstY: (canvas.height - icon.height) ~/ 2,
  );

  _writePng(canvas, outputPath);
}

void _writeBranding({
  required String outputPath,
  required _SplashTone tone,
}) {
  final canvas = _transparentImage(width: 1200, height: 240);
  final wordmark = _buildWordmark(
    tone: tone,
    font: img.arial48,
    scale: 2,
  );

  img.compositeImage(
    canvas,
    wordmark,
    dstX: (canvas.width - wordmark.width) ~/ 2,
    dstY: (canvas.height - wordmark.height) ~/ 2,
  );

  _writePng(canvas, outputPath);
}

img.Image _buildWordmark({
  required _SplashTone tone,
  required img.BitmapFont font,
  required int scale,
}) {
  final primary = tone == _SplashTone.light ? _darkText : _lightText;
  final accent = tone == _SplashTone.light ? _darkAccent : _lightAccent;

  final contract = _renderText(
    'Zero ',
    font: font,
    color: primary,
  );
  final sign = _renderText(
    'Infra',
    font: font,
    color: accent,
  );
  final send = _renderText(
    ' Starter',
    font: font,
    color: primary,
  );

  const gap = 2;
  final unscaled = _transparentImage(
    width: contract.width + sign.width + send.width + gap * 2,
    height: _max3(contract.height, sign.height, send.height),
  );

  var x = 0;
  img.compositeImage(
    unscaled,
    contract,
    dstX: x,
    dstY: (unscaled.height - contract.height) ~/ 2,
  );
  x += contract.width + gap;

  img.compositeImage(
    unscaled,
    sign,
    dstX: x,
    dstY: (unscaled.height - sign.height) ~/ 2,
  );
  x += sign.width + gap;

  img.compositeImage(
    unscaled,
    send,
    dstX: x,
    dstY: (unscaled.height - send.height) ~/ 2,
  );

  return img.copyResize(
    unscaled,
    width: unscaled.width * scale,
    height: unscaled.height * scale,
    interpolation: img.Interpolation.cubic,
  );
}

img.Image _renderText(
  String value, {
  required img.BitmapFont font,
  required _Rgba color,
}) {
  // Render onto an oversized transparent surface first. The alpha scan below
  // trims it without depending on private BitmapFont measurement APIs.
  final surface = _transparentImage(width: 900, height: 150);
  img.drawString(
    surface,
    value,
    font: font,
    x: 24,
    y: 24,
    color: color.toImageColor(),
  );

  return _trimTransparentPixels(surface, padding: 2);
}

img.Image _trimTransparentPixels(
  img.Image source, {
  required int padding,
}) {
  var minX = source.width;
  var minY = source.height;
  var maxX = -1;
  var maxY = -1;

  for (var y = 0; y < source.height; y++) {
    for (var x = 0; x < source.width; x++) {
      if (source.getPixel(x, y).a > 0) {
        if (x < minX) minX = x;
        if (y < minY) minY = y;
        if (x > maxX) maxX = x;
        if (y > maxY) maxY = y;
      }
    }
  }

  if (maxX < minX || maxY < minY) {
    return _transparentImage(width: 1, height: 1);
  }

  final cropX = (minX - padding).clamp(0, source.width - 1).toInt();
  final cropY = (minY - padding).clamp(0, source.height - 1).toInt();
  final cropRight =
      (maxX + padding).clamp(0, source.width - 1).toInt();
  final cropBottom =
      (maxY + padding).clamp(0, source.height - 1).toInt();

  return img.copyCrop(
    source,
    x: cropX,
    y: cropY,
    width: cropRight - cropX + 1,
    height: cropBottom - cropY + 1,
  );
}

img.Image _transparentImage({
  required int width,
  required int height,
}) {
  final image = img.Image(
    width: width,
    height: height,
    numChannels: 4,
  );
  img.fill(
    image,
    color: img.ColorRgba8(0, 0, 0, 0),
  );
  return image;
}

void _writePng(img.Image image, String outputPath) {
  File(outputPath).writeAsBytesSync(
    img.encodePng(image, level: 9),
  );
}

int _max3(int first, int second, int third) {
  var result = first;
  if (second > result) result = second;
  if (third > result) result = third;
  return result;
}

enum _SplashTone { light, dark }

class _Rgba {
  const _Rgba(this.red, this.green, this.blue, this.alpha);

  final int red;
  final int green;
  final int blue;
  final int alpha;

  img.ColorRgba8 toImageColor() {
    return img.ColorRgba8(red, green, blue, alpha);
  }
}
