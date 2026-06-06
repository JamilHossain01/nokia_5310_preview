import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../models/button_info.dart';

class NokiaPhonePainter extends CustomPainter {
  final List<ButtonLayout> buttonLayouts;
  final double drawingProgress;

  NokiaPhonePainter({
    required this.buttonLayouts,
    this.drawingProgress = 1.0,
  });

  void drawAnimatedPath(Canvas canvas, Path path, Paint paint, double progress) {
    if (progress >= 1.0) {
      canvas.drawPath(path, paint);
      return;
    }
    final ui.PathMetrics pathMetrics = path.computeMetrics();
    for (ui.PathMetric pathMetric in pathMetrics) {
      final double extractLength = pathMetric.length * progress;
      final Path extractedPath = pathMetric.extractPath(0.0, extractLength);
      canvas.drawPath(extractedPath, paint);
    }
  }

  Paint getBtnPaint(Rect rect, double fadeProgress) {
    return Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF404040).withAlpha((255 * fadeProgress).toInt()),
          const Color(0xFF222222).withAlpha((255 * fadeProgress).toInt()),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.fill;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double lineProgress = (drawingProgress / 0.8).clamp(0.0, 1.0);
    final double fadeProgress = ((drawingProgress - 0.8) / 0.2).clamp(0.0, 1.0);

    final Paint outlinePaint = Paint()
      ..color = Colors.white.withAlpha((255 * (1.0 - fadeProgress * 0.8)).toInt())
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final double w = size.width;
    final double h = size.height;

    // Nokia 5310 Body (Slimmer, more rectangular)
    final Path phonePath = Path();
    final double rBody = w * 0.08;
    phonePath.addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), Radius.circular(rBody)));

    if (lineProgress > 0) {
      drawAnimatedPath(canvas, phonePath, outlinePaint, lineProgress);
    }

    if (fadeProgress > 0) {
      // Main Body
      final Paint bodyPaint = Paint()
        ..color = const Color(0xFF1A1A1A).withAlpha((255 * fadeProgress).toInt())
        ..style = PaintingStyle.fill;
      canvas.drawPath(phonePath, bodyPaint);

      // Side Red Accents (Signature 5310)
      final Paint redAccentPaint = Paint()
        ..color = const Color(0xFFE53935).withAlpha((255 * fadeProgress).toInt())
        ..style = PaintingStyle.fill;
      
      final double sideWidth = w * 0.08;
      // Left side strip
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(0, h * 0.05, sideWidth, h * 0.4),
          topRight: const Radius.circular(4),
          bottomRight: const Radius.circular(4),
        ),
        redAccentPaint,
      );
      // Right side strip
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(w - sideWidth, h * 0.05, sideWidth, h * 0.4),
          topLeft: const Radius.circular(4),
          bottomLeft: const Radius.circular(4),
        ),
        redAccentPaint,
      );
    }

    // Earpiece (Silver/White strip)
    final Rect earpieceRect = Rect.fromCenter(
      center: Offset(w / 2, h * 0.04),
      width: w * 0.2,
      height: h * 0.008,
    );
    if (fadeProgress > 0) {
      canvas.drawRRect(RRect.fromRectAndRadius(earpieceRect, const Radius.circular(2)), Paint()..color = Colors.white38);
    }

    // Display Bezel
    final double bezelTop = h * 0.07;
    final double bezelHeight = h * 0.32;
    final double bezelWidth = w * 0.84;
    final Rect bezelRect = Rect.fromCenter(center: Offset(w/2, bezelTop + bezelHeight/2), width: bezelWidth, height: bezelHeight);
    
    if (fadeProgress > 0) {
      canvas.drawRect(bezelRect, Paint()..color = Colors.black);
      
      // Screen Content (Music Player Look)
      final Rect displayRect = bezelRect.deflate(w * 0.02);
      canvas.drawRect(displayRect, Paint()..color = const Color(0xFF121212));

      // Album Art Placeholder
      final double artSize = displayRect.width * 0.4;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(displayRect.center.dx - artSize/2, displayRect.top + 20, artSize, artSize), const Radius.circular(8)),
        Paint()..shader = const LinearGradient(colors: [Color(0xFFE53935), Color(0xFFB71C1C)]).createShader(displayRect),
      );

      final TextPainter trackPainter = TextPainter(
        text: TextSpan(text: 'XpressMusic', style: TextStyle(color: Colors.white, fontSize: w * 0.04, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      trackPainter.paint(canvas, Offset(w/2 - trackPainter.width/2, displayRect.top + 20 + artSize + 10));

      final TextPainter artistPainter = TextPainter(
        text: TextSpan(text: 'Nokia 5310', style: TextStyle(color: Colors.white70, fontSize: w * 0.03)),
        textDirection: TextDirection.ltr,
      )..layout();
      artistPainter.paint(canvas, Offset(w/2 - artistPainter.width/2, displayRect.top + 20 + artSize + 10 + trackPainter.height));
    }

    // Draw Buttons
    for (final ButtonLayout layout in buttonLayouts) {
      if (['scrollUp', 'scrollDown', 'scrollLeft', 'scrollRight'].contains(layout.definition.id)) continue;

      if (layout.definition.id.startsWith('music')) {
        if (fadeProgress > 0) {
          final iconData = layout.definition.id == 'musicPrev' ? Icons.skip_previous : (layout.definition.id == 'musicPlay' ? Icons.play_arrow : Icons.skip_next);
          final TextPainter iconPainter = TextPainter(
            text: TextSpan(
              text: String.fromCharCode(iconData.codePoint),
              style: TextStyle(color: Colors.white, fontSize: w * 0.04, fontFamily: iconData.fontFamily, package: iconData.fontPackage),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          iconPainter.paint(canvas, Offset(layout.centerPoint.dx - iconPainter.width/2, layout.centerPoint.dy - iconPainter.height/2));
        }
        continue;
      }

      if (layout.definition.id == 'scrollCenter') {
        final up = buttonLayouts.firstWhere((e) => e.definition.id == 'scrollUp');
        final down = buttonLayouts.firstWhere((e) => e.definition.id == 'scrollDown');
        final left = buttonLayouts.firstWhere((e) => e.definition.id == 'scrollLeft');
        final right = buttonLayouts.firstWhere((e) => e.definition.id == 'scrollRight');
        
        final Rect outerDpadRect = Rect.fromLTRB(left.hitArea.getBounds().left, up.hitArea.getBounds().top, right.hitArea.getBounds().right, down.hitArea.getBounds().bottom);
        if (fadeProgress > 0) {
          // D-Pad Silver/White
          canvas.drawRRect(RRect.fromRectAndRadius(outerDpadRect, const Radius.circular(8)), Paint()..color = const Color(0xFFE0E0E0));
          canvas.drawRRect(RRect.fromRectAndRadius(layout.hitArea.getBounds(), const Radius.circular(4)), Paint()..color = const Color(0xFFBDBDBD));
        }
        continue;
      }

      if (fadeProgress > 0) {
        final Paint btnPaint = Paint()..color = const Color(0xFF333333)..style = PaintingStyle.fill;
        canvas.drawPath(layout.hitArea, btnPaint);
        canvas.drawPath(layout.hitArea, Paint()..color = Colors.black26..style = PaintingStyle.stroke..strokeWidth = 1);

        // Labels
        String label = '';
        switch(layout.definition.id) {
          case 'num1': label = '1'; break;
          case 'num2': label = '2'; break;
          case 'num3': label = '3'; break;
          case 'num4': label = '4'; break;
          case 'num5': label = '5'; break;
          case 'num6': label = '6'; break;
          case 'num7': label = '7'; break;
          case 'num8': label = '8'; break;
          case 'num9': label = '9'; break;
          case 'star': label = '*'; break;
          case 'num0': label = '0'; break;
          case 'hash': label = '#'; break;
          case 'call': label = '📞'; break;
          case 'endCall': label = '🔴'; break;
        }

        if (label.isNotEmpty) {
           final TextPainter tp = TextPainter(
            text: TextSpan(text: label, style: TextStyle(color: (layout.definition.id == 'call' ? Colors.green : (layout.definition.id == 'endCall' ? Colors.red : Colors.white)), fontSize: w * 0.05)),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, Offset(layout.centerPoint.dx - tp.width/2, layout.centerPoint.dy - tp.height/2));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant NokiaPhonePainter oldDelegate) {
    return oldDelegate.drawingProgress != drawingProgress || oldDelegate.buttonLayouts != buttonLayouts;
  }
}
