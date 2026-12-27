import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Generates high-resolution ELSEWHERE app icon, adaptive foreground, and splash PNGs.
/// Matches `ElsewhereBrandMark` geometry and palette precisely.
void main() {
  Directory('assets/branding').createSync(recursive: true);

  final fullIcon = _renderMark(size: 1024, withBackground: true, scale: 0.78);
  File('assets/branding/elsewhere_icon.png')
      .writeAsBytesSync(img.encodePng(fullIcon));

  final foreground = _renderMark(size: 1024, withBackground: false, scale: 0.60);
  File('assets/branding/elsewhere_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));

  final splash = _renderMark(size: 512, withBackground: false, scale: 0.80);
  File('assets/branding/elsewhere_splash.png')
      .writeAsBytesSync(img.encodePng(splash));

  // Also emit directly into Android drawable-nodpi for native launch screen.
  final drawableDir = Directory('android/app/src/main/res/drawable-nodpi');
  drawableDir.createSync(recursive: true);
  final splashAndroid = _renderMark(size: 384, withBackground: false, scale: 0.76);
  File('${drawableDir.path}/elsewhere_splash_logo.png')
      .writeAsBytesSync(img.encodePng(splashAndroid));

  stdout.writeln('Generated ELSEWHERE branding assets successfully.');
}

double _sdRoundedBox(
  double px,
  double py,
  double cx,
  double cy,
  double halfW,
  double halfH,
  double r,
) {
  final dx = (px - cx).abs() - (halfW - r);
  final dy = (py - cy).abs() - (halfH - r);
  final outside = math.sqrt(
    math.pow(math.max(dx, 0.0), 2) + math.pow(math.max(dy, 0.0), 2),
  );
  final inside = math.min(math.max(dx, dy), 0.0);
  return outside + inside - r;
}

double _clamp01(double v) => v < 0 ? 0 : (v > 1 ? 1 : v);

img.Image _blendPixel(
  img.Image canvas,
  int x,
  int y,
  double r,
  double g,
  double b,
  double a,
) {
  if (a <= 0.001) return canvas;
  final existing = canvas.getPixel(x, y);
  final er = existing.r.toDouble();
  final eg = existing.g.toDouble();
  final eb = existing.b.toDouble();
  final ea = existing.a.toDouble() / 255.0;

  final outA = a + ea * (1 - a);
  if (outA <= 0.0001) {
    canvas.setPixelRgba(x, y, 0, 0, 0, 0);
    return canvas;
  }
  final outR = (r * a + er * ea * (1 - a)) / outA;
  final outG = (g * a + eg * ea * (1 - a)) / outA;
  final outB = (b * a + eb * ea * (1 - a)) / outA;
  canvas.setPixelRgba(
    x,
    y,
    outR.round().clamp(0, 255),
    outG.round().clamp(0, 255),
    outB.round().clamp(0, 255),
    (outA * 255).round().clamp(0, 255),
  );
  return canvas;
}

img.Image _renderMark({
  required int size,
  required bool withBackground,
  required double scale,
}) {
  final image = img.Image(width: size, height: size, numChannels: 4);
  final invSize = 1.0 / size;
  final aa = 1.6 * invSize;

  // Portal geometry in normalized [0..1] space scaled around center (0.5, 0.5).
  double norm(double v) => (v - 0.5) / scale + 0.5;

  final leftCx = 0.37;
  final leftCy = 0.46;
  final rightCx = 0.63;
  final rightCy = 0.54;
  final halfW = 0.21;
  final halfH = 0.28;
  final rad = 0.115;
  final strokeHalf = 0.022;

  for (int y = 0; y < size; y++) {
    final v = (y + 0.5) * invSize;
    for (int x = 0; x < size; x++) {
      final u = (x + 0.5) * invSize;

      if (withBackground) {
        // Obsidian charcoal canvas (#0E0E11) with soft radial violet aura.
        final dx = u - 0.5;
        final dy = v - 0.48;
        final dist = math.sqrt(dx * dx + dy * dy);
        final glow = math.pow(_clamp01(1.0 - dist / 0.66), 2.1).toDouble();
        final bgR = 14 + glow * 28;
        final bgG = 14 + glow * 21;
        final bgB = 17 + glow * 48;
        image.setPixelRgba(
          x,
          y,
          bgR.round().clamp(0, 255),
          bgG.round().clamp(0, 255),
          bgB.round().clamp(0, 255),
          255,
        );
      } else {
        image.setPixelRgba(x, y, 0, 0, 0, 0);
      }

      final su = norm(u);
      final sv = norm(v);

      // Left window (your world)
      final dLeft = _sdRoundedBox(su, sv, leftCx, leftCy, halfW, halfH, rad);
      if (dLeft < aa) {
        final fillAlpha = _clamp01((-dLeft) / aa) * 0.94;
        _blendPixel(image, x, y, 7, 7, 10, fillAlpha);
      }
      final leftRing = (dLeft.abs() - strokeHalf);
      if (leftRing < aa) {
        final a = _clamp01((-leftRing) / aa);
        final t = _clamp01(((su - (leftCx - halfW)) + (sv - (leftCy - halfH))) / (2 * (halfW + halfH)));
        final r = 186 * (1 - t) + 115 * t;
        final g = 177 * (1 - t) + 98 * t;
        final b = 247 * (1 - t) + 210 * t;
        _blendPixel(image, x, y, r, g, b, a * (0.95 - t * 0.45));
      }

      // Right window (stranger's world)
      final dRight = _sdRoundedBox(su, sv, rightCx, rightCy, halfW, halfH, rad);
      if (dRight < aa) {
        final fillAlpha = _clamp01((-dRight) / aa) * 0.95;
        final t = _clamp01((sv - (rightCy - halfH)) / (2 * halfH));
        _blendPixel(
          image,
          x,
          y,
          32 * (1 - t) + 15 * t,
          26 * (1 - t) + 15 * t,
          56 * (1 - t) + 22 * t,
          fillAlpha,
        );
      }
      final rightRing = (dRight.abs() - strokeHalf);
      if (rightRing < aa) {
        final a = _clamp01((-rightRing) / aa);
        final t = _clamp01(((sv - (rightCy - halfH))) / (2 * halfH));
        final r = 214 * (1 - t) + 142 * t;
        final g = 208 * (1 - t) + 124 * t;
        final b = 252 * (1 - t) + 232 * t;
        _blendPixel(image, x, y, r, g, b, a);
      }

      // Orbital meridian arcs around intersection (0.5, 0.5)
      final ox = su - 0.5;
      final oy = sv - 0.5;
      final oDist = math.sqrt(ox * ox + oy * oy);
      final ringD = (oDist - 0.138).abs() - 0.011;
      if (ringD < aa) {
        final angle = math.atan2(oy, ox);
        final inArc1 = angle > -2.0 && angle < 0.7;
        final inArc2 = angle > 1.15 || angle < -2.75;
        if (inArc1 || inArc2) {
          final a = _clamp01((-ringD) / aa) * 0.72;
          _blendPixel(image, x, y, 186, 177, 247, a);
        }
      }

      // Subtle glow + luminous center dot at overlap
      if (oDist < 0.16) {
        final dotGlow = math.pow(_clamp01(1.0 - oDist / 0.16), 3.0).toDouble();
        _blendPixel(image, x, y, 186, 177, 247, dotGlow * 0.25);
      }
      final dotD = oDist - 0.05;
      if (dotD < aa) {
        final a = _clamp01((-dotD) / aa);
        _blendPixel(image, x, y, 224, 219, 255, a);
      }
    }
  }

  return image;
}
