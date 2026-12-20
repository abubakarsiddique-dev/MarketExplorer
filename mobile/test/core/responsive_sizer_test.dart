import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/responsive/responsive_sizer.dart';

void main() {
  tearDown(() {
    SizeUtils.setScreenSize(
      const BoxConstraints.tightFor(width: 360, height: 800),
      Orientation.portrait,
    );
  });

  group('SizeUtils & ResponsiveExtension', () {
    test('360x800 baseline returns input values', () {
      SizeUtils.setScreenSize(
        BoxConstraints.tight(const Size(360, 800)),
        Orientation.portrait,
      );

      expect(100.w, 100.0);
      expect(100.h, 100.0);
      expect(16.sp, 16.0);
      expect(16.fSize, 16.0);
      expect(24.adaptSize, 24.0);
    });

    test('720x1600 scales .w to 200 and .sp to min(width, height) scale', () {
      SizeUtils.setScreenSize(
        BoxConstraints.tight(const Size(720, 1600)),
        Orientation.portrait,
      );

      expect(100.w, 200.0);
      expect(100.h, 200.0);
      expect(10.sp, 20.0);

      // Non-uniform aspect ratio: 720x800 -> width scale 2.0, height scale 1.0
      SizeUtils.setScreenSize(
        BoxConstraints.tight(const Size(720, 800)),
        Orientation.portrait,
      );
      expect(100.w, 200.0);
      expect(100.h, 100.0);
      expect(10.sp, 10.0);
    });

    test('deviceType breakpoints: mobile < 600, tablet >= 600, desktop >= 900',
        () {
      SizeUtils.setScreenSize(
        BoxConstraints.tight(const Size(599, 800)),
        Orientation.portrait,
      );
      expect(SizeUtils.deviceType, DeviceType.mobile);

      SizeUtils.setScreenSize(
        BoxConstraints.tight(const Size(600, 800)),
        Orientation.portrait,
      );
      expect(SizeUtils.deviceType, DeviceType.tablet);

      SizeUtils.setScreenSize(
        BoxConstraints.tight(const Size(899, 800)),
        Orientation.portrait,
      );
      expect(SizeUtils.deviceType, DeviceType.tablet);

      SizeUtils.setScreenSize(
        BoxConstraints.tight(const Size(900, 800)),
        Orientation.portrait,
      );
      expect(SizeUtils.deviceType, DeviceType.desktop);
    });
  });
}
