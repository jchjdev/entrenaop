import 'pro_purchases.dart';

ProNativeStore? billingChannel(String? receiptStore, ProNativeStore? device) =>
    switch (receiptStore?.toUpperCase()) {
      'APP_STORE' || 'APPLE' => ProNativeStore.apple,
      'PLAY_STORE' || 'GOOGLE' => ProNativeStore.google,
      _ => device,
    };

extension ProChannel on ProNativeStore {
  String get label => this == ProNativeStore.apple ? 'Apple' : 'Google Play';
  String get withdrawal => this == ProNativeStore.apple
      ? 'En España, Apple indica 14 días desde la recepción del recibo para la suscripción inicial, con excepciones para contenido digital de entrega inmediata. En el historial de compras de tu cuenta de Apple, selecciona el pedido, elige «Desistir de la transacción» si aparece y confirma en la web. Si falta la opción, consulta las condiciones para enviar una declaración a Apple.'
      : 'En España, Google indica 14 días desde la compra para desistir de servicios. El contenido digital de entrega inmediata puede estar excluido. Comunica tu decisión a Google Commerce Limited. Si el formulario abre la ayuda general, contacta con Google Play o consulta las vías de sus condiciones.';
  Uri get history => Uri.parse(
    this == ProNativeStore.apple
        ? 'https://reportaproblem.apple.com/'
        : 'https://support.google.com/googleplay/contact/withdrawal_form?hl=es',
  );
  Uri get refund => this == ProNativeStore.apple
      ? history
      : Uri.parse(
          'https://support.google.com/googleplay/workflow/9813244?hl=es',
        );
  Uri get support => Uri.parse(
    this == ProNativeStore.apple
        ? 'https://support.apple.com/es-es/billing'
        : 'https://support.google.com/googleplay/gethelp?hl=es',
  );
  Uri get policy => Uri.parse(
    this == ProNativeStore.apple
        ? 'https://www.apple.com/legal/internet-services/itunes/es/terms.html'
        : 'https://play.google.com/intl/es_es/about/play-terms/index.html',
  );
}
