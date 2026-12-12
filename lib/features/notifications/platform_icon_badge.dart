import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class PlatformIconBadge {
  static const _channel = MethodChannel('es.entrenaop/notification_badge');

  static Future<void> update(int count) async {
    if (kIsWeb ||
        (defaultTargetPlatform != TargetPlatform.iOS &&
            defaultTargetPlatform != TargetPlatform.android)) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('setCount', count);
    } on PlatformException {
      // El indicador del sistema es opcional; la bandeja sigue disponible.
    } on MissingPluginException {
      // Una compilación sin el canal nativo no impide consultar los avisos.
    }
  }
}
