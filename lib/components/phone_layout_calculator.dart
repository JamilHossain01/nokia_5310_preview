import 'dart:ui';
import '../models/button_info.dart';
import 'phone_constants.dart';

class PhoneLayoutCalculator {
  static List<ButtonLayout> calculateLayouts(Size size) {
    List<ButtonLayout> layouts = [];

    // Screen bezel area for music buttons
    final double bezelTop = size.height * 0.07;
    final double bezelHeight = size.height * 0.32;
    final double musicBtnHeight = bezelHeight / 3;
    final double musicBtnWidth = size.width * 0.08;

    // Music Buttons (Left side of screen)
    final musicIds = ['musicPrev', 'musicPlay', 'musicNext'];
    for (int i = 0; i < 3; i++) {
      final rect = Rect.fromLTWH(0, bezelTop + i * musicBtnHeight, musicBtnWidth, musicBtnHeight);
      layouts.add(ButtonLayout(
        definition: PhoneConstants.buttonDefinitions.firstWhere((e) => e.id == musicIds[i]),
        hitArea: Path()..addRect(rect),
        centerPoint: rect.center,
      ));
    }

    final double keypadTop = size.height * 0.48;
    final double keypadBottom = size.height * 0.96;
    final double keypadHeight = keypadBottom - keypadTop;
    final double marginX = size.width * 0.08;
    final double keypadWidth = size.width - marginX * 2;
    
    final double gapX = size.width * 0.02;
    final double gapY = size.height * 0.01;

    final double navHeight = keypadHeight * 0.25;
    final double numAreaHeight = keypadHeight - navHeight - gapY;
    final double numRowHeight = (numAreaHeight - gapY * 3) / 4;
    final double colWidth = (keypadWidth - gapX * 2) / 3;

    Path createPath(Rect rect, {double tl = 0, double tr = 0, double bl = 0, double br = 0}) {
      return Path()..addRRect(RRect.fromRectAndCorners(
        rect,
        topLeft: Radius.circular(tl),
        topRight: Radius.circular(tr),
        bottomLeft: Radius.circular(bl),
        bottomRight: Radius.circular(br),
      ));
    }

    final double navTop = keypadTop;
    final double sideBtnWidth = keypadWidth * 0.28;
    final double dpadWidth = keypadWidth - sideBtnWidth * 2 - gapX * 2;

    // Left side buttons (Selection + Call)
    final Rect leftAreaRect = Rect.fromLTWH(marginX, navTop, sideBtnWidth, navHeight);
    layouts.add(ButtonLayout(
      definition: PhoneConstants.buttonDefinitions.firstWhere((e) => e.id == 'leftSelection'),
      hitArea: createPath(Rect.fromLTRB(leftAreaRect.left, leftAreaRect.top, leftAreaRect.right, leftAreaRect.top + leftAreaRect.height * 0.45), tl: 8, tr: 8),
      centerPoint: Offset(leftAreaRect.center.dx, leftAreaRect.top + leftAreaRect.height * 0.225),
    ));
    layouts.add(ButtonLayout(
      definition: PhoneConstants.buttonDefinitions.firstWhere((e) => e.id == 'call'),
      hitArea: createPath(Rect.fromLTRB(leftAreaRect.left, leftAreaRect.top + leftAreaRect.height * 0.55, leftAreaRect.right, leftAreaRect.bottom), bl: 8, br: 8),
      centerPoint: Offset(leftAreaRect.center.dx, leftAreaRect.bottom - leftAreaRect.height * 0.225),
    ));

    // Right side buttons (Right Selection + End Call)
    final Rect rightAreaRect = Rect.fromLTWH(marginX + sideBtnWidth + gapX * 2 + dpadWidth, navTop, sideBtnWidth, navHeight);
    layouts.add(ButtonLayout(
      definition: PhoneConstants.buttonDefinitions.firstWhere((e) => e.id == 'rightSelection'),
      hitArea: createPath(Rect.fromLTRB(rightAreaRect.left, rightAreaRect.top, rightAreaRect.right, rightAreaRect.top + rightAreaRect.height * 0.45), tl: 8, tr: 8),
      centerPoint: Offset(rightAreaRect.center.dx, rightAreaRect.top + rightAreaRect.height * 0.225),
    ));
    layouts.add(ButtonLayout(
      definition: PhoneConstants.buttonDefinitions.firstWhere((e) => e.id == 'endCall'),
      hitArea: createPath(Rect.fromLTRB(rightAreaRect.left, rightAreaRect.top + rightAreaRect.height * 0.55, rightAreaRect.right, rightAreaRect.bottom), bl: 8, br: 8),
      centerPoint: Offset(rightAreaRect.center.dx, rightAreaRect.bottom - rightAreaRect.height * 0.225),
    ));

    // D-Pad
    final Rect dpadRect = Rect.fromLTWH(marginX + sideBtnWidth + gapX, navTop, dpadWidth, navHeight);
    final Offset centerDpad = dpadRect.center;
    final double outerPadW = dpadRect.width;
    final double outerPadH = dpadRect.height;
    
    layouts.add(ButtonLayout(
      definition: PhoneConstants.buttonDefinitions.firstWhere((e) => e.id == 'scrollUp'),
      hitArea: createPath(Rect.fromLTRB(centerDpad.dx - outerPadW / 2, centerDpad.dy - outerPadH / 2, centerDpad.dx + outerPadW / 2, centerDpad.dy - outerPadH * 0.25)),
      centerPoint: Offset(centerDpad.dx, centerDpad.dy - outerPadH * 0.35),
    ));
    layouts.add(ButtonLayout(
      definition: PhoneConstants.buttonDefinitions.firstWhere((e) => e.id == 'scrollDown'),
      hitArea: createPath(Rect.fromLTRB(centerDpad.dx - outerPadW / 2, centerDpad.dy + outerPadH * 0.25, centerDpad.dx + outerPadW / 2, centerDpad.dy + outerPadH / 2)),
      centerPoint: Offset(centerDpad.dx, centerDpad.dy + outerPadH * 0.35),
    ));
    layouts.add(ButtonLayout(
      definition: PhoneConstants.buttonDefinitions.firstWhere((e) => e.id == 'scrollLeft'),
      hitArea: createPath(Rect.fromLTRB(centerDpad.dx - outerPadW / 2, centerDpad.dy - outerPadH * 0.25, centerDpad.dx - outerPadW * 0.25, centerDpad.dy + outerPadH * 0.25)),
      centerPoint: Offset(centerDpad.dx - outerPadW * 0.35, centerDpad.dy),
    ));
    layouts.add(ButtonLayout(
      definition: PhoneConstants.buttonDefinitions.firstWhere((e) => e.id == 'scrollRight'),
      hitArea: createPath(Rect.fromLTRB(centerDpad.dx + outerPadW * 0.25, centerDpad.dy - outerPadH * 0.25, centerDpad.dx + outerPadW / 2, centerDpad.dy + outerPadH * 0.25)),
      centerPoint: Offset(centerDpad.dx + outerPadW * 0.35, centerDpad.dy),
    ));
    layouts.add(ButtonLayout(
      definition: PhoneConstants.buttonDefinitions.firstWhere((e) => e.id == 'scrollCenter'),
      hitArea: createPath(Rect.fromLTRB(centerDpad.dx - outerPadW * 0.2, centerDpad.dy - outerPadH * 0.2, centerDpad.dx + outerPadW * 0.2, centerDpad.dy + outerPadH * 0.2), tl: 4, tr: 4, bl: 4, br: 4),
      centerPoint: centerDpad,
    ));

    final double numpadTop = navTop + navHeight + gapY;
    final double numRadius = 6.0;

    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 3; col++) {
        String id = '';
        if (row == 0) {
          id = 'num${col + 1}';
        } else if (row == 1) {
          id = 'num${col + 4}';
        } else if (row == 2) {
          id = 'num${col + 7}';
        } else {
          if (col == 0) {
            id = 'star';
          } else if (col == 1) {
            id = 'num0';
          } else {
            id = 'hash';
          }
        }

        final double left = marginX + col * colWidth + (col > 0 ? gapX * col : 0);
        final double top = numpadTop + row * numRowHeight + (row > 0 ? gapY * row : 0);
        final double right = left + colWidth;
        final double bottom = top + numRowHeight;

        final Rect btnRect = Rect.fromLTRB(left, top, right, bottom);
        final Path path = createPath(btnRect, tl: numRadius, tr: numRadius, bl: numRadius, br: numRadius);
        
        final def = PhoneConstants.buttonDefinitions.firstWhere((element) => element.id == id);
        layouts.add(ButtonLayout(definition: def, hitArea: path, centerPoint: btnRect.center));
      }
    }

    return layouts;
  }
}
