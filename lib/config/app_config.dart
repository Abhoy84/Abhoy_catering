/// Build-time configuration, supplied with `--dart-define-from-file=env.json`.
///
/// `env.json` is git-ignored; copy `env.example.json` to create it. When a
/// value is missing the feature that needs it is skipped rather than crashing.
class AppConfig {
  const AppConfig._();

  static const emailJsServiceId = String.fromEnvironment('EMAILJS_SERVICE_ID');
  static const emailJsCustomerTemplateId =
      String.fromEnvironment('EMAILJS_CUSTOMER_TEMPLATE_ID');
  static const emailJsOwnerTemplateId =
      String.fromEnvironment('EMAILJS_OWNER_TEMPLATE_ID');
  static const emailJsPublicKey = String.fromEnvironment('EMAILJS_PUBLIC_KEY');
  static const ownerEmail = String.fromEnvironment('OWNER_EMAIL');
  static const whatsAppNumber = String.fromEnvironment(
    'WHATSAPP_NUMBER',
    defaultValue: '+917364814984',
  );

  static bool get isEmailConfigured =>
      emailJsServiceId.isNotEmpty &&
      emailJsCustomerTemplateId.isNotEmpty &&
      emailJsOwnerTemplateId.isNotEmpty &&
      emailJsPublicKey.isNotEmpty &&
      ownerEmail.isNotEmpty;
}
