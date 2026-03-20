library;

import 'dart:io' show Platform;

final String platformName = Platform.isAndroid
    ? 'android'
    : Platform.isIOS
    ? 'ios'
    : 'unknown';
