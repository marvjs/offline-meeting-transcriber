import 'package:flutter/material.dart';

/// Represents the visual variant of the application logo.
enum AppLogoVariant {
  /// Displays the icon and application wordmark.
  horizontal,

  /// Displays only the contract-signing icon.
  icon,
}

/// Determines which contrast palette the logo uses.
enum _AppLogoTone { dark, light }

/// A programmatic logo for Contract Sign & Send.
///
/// The logo combines a contract document, completion mark, and signing stroke.
/// It does not depend on an external image asset.
class AppLogo extends StatelessWidget {
  const AppLogo._({required this.variant, required _AppLogoTone tone})
    : _tone = tone;

  /// Logo for light application surfaces.
  ///
  /// The name is retained for compatibility with the original starter API.
  AppLogo.dark({this.variant = AppLogoVariant.horizontal, super.key})
    : _tone = _AppLogoTone.dark;

  /// Logo for dark application surfaces.
  ///
  /// The name is retained for compatibility with the original starter API.
  AppLogo.light({this.variant = AppLogoVariant.horizontal, super.key})
    : _tone = _AppLogoTone.light;

  final AppLogoVariant variant;
  final _AppLogoTone _tone;

  bool get _usesLightForeground => _tone == _AppLogoTone.light;

  @override
  Widget build(BuildContext context) {
    final mark = _ContractSignMark(
      tone: _tone,
      size: variant == AppLogoVariant.icon ? 46 : 36,
    );

    if (variant == AppLogoVariant.icon) {
      return Semantics(
        image: true,
        label: 'Contract Sign & Send',
        child: SizedBox.square(dimension: 52, child: Center(child: mark)),
      );
    }

    final primaryTextColor = _usesLightForeground
        ? Colors.white
        : const Color(0xFF102A2B);

    final accentTextColor = _usesLightForeground
        ? const Color(0xFF70E1D1)
        : const Color(0xFF087F73);

    return Semantics(
      image: true,
      label: 'Contract Sign & Send',
      child: SizedBox(
        height: 44,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            mark,
            const SizedBox(width: 10),
            Flexible(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Contract ',
                      style: TextStyle(color: primaryTextColor),
                    ),
                    TextSpan(
                      text: 'Sign',
                      style: TextStyle(color: accentTextColor),
                    ),
                    TextSpan(
                      text: ' & Send',
                      style: TextStyle(color: primaryTextColor),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: const TextStyle(
                  fontSize: 17,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContractSignMark extends StatelessWidget {
  const _ContractSignMark({required this.tone, required this.size});

  final _AppLogoTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isLight = tone == _AppLogoTone.light;

    final backgroundColor = isLight
        ? const Color(0xFF70E1D1)
        : const Color(0xFF087F73);

    final documentColor = isLight ? const Color(0xFF102A2B) : Colors.white;

    final signatureColor = isLight ? Colors.white : const Color(0xFF9CF2E7);

    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isLight
                ? const [Color(0xFF70E1D1), Color(0xFF27B5A6)]
                : const [Color(0xFF087F73), Color(0xFF075F59)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(size * 0.28),
          boxShadow: [
            BoxShadow(
              color: backgroundColor.withAlpha(70),
              blurRadius: size * 0.22,
              offset: Offset(0, size * 0.08),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: size * 0.24,
              top: size * 0.16,
              width: size * 0.48,
              height: size * 0.60,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: documentColor,
                  borderRadius: BorderRadius.circular(size * 0.08),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: size * 0.09,
                      right: size * 0.09,
                      top: size * 0.11,
                      height: 2,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    Positioned(
                      left: size * 0.09,
                      right: size * 0.17,
                      top: size * 0.22,
                      height: 2,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: backgroundColor.withAlpha(170),
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                    Positioned(
                      right: size * 0.06,
                      bottom: size * 0.04,
                      child: Icon(
                        Icons.check,
                        size: size * 0.18,
                        color: backgroundColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: size * 0.12,
              right: size * 0.08,
              bottom: size * 0.11,
              height: size * 0.25,
              child: CustomPaint(
                painter: _SignatureStrokePainter(
                  color: signatureColor,
                  strokeWidth: size * 0.065,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignatureStrokePainter extends CustomPainter {
  const _SignatureStrokePainter({
    required this.color,
    required this.strokeWidth,
  });

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.02, size.height * 0.70)
      ..cubicTo(
        size.width * 0.14,
        size.height * 0.05,
        size.width * 0.22,
        size.height * 0.98,
        size.width * 0.34,
        size.height * 0.47,
      )
      ..cubicTo(
        size.width * 0.44,
        size.height * 0.05,
        size.width * 0.48,
        size.height * 0.93,
        size.width * 0.59,
        size.height * 0.57,
      )
      ..cubicTo(
        size.width * 0.69,
        size.height * 0.26,
        size.width * 0.74,
        size.height * 0.70,
        size.width * 0.84,
        size.height * 0.46,
      )
      ..quadraticBezierTo(
        size.width * 0.90,
        size.height * 0.34,
        size.width * 0.98,
        size.height * 0.38,
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SignatureStrokePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}
