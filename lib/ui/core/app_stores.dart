/// Where teachers download eGrado. Keep in step with the store buttons on
/// the landing page (`web/index.html`).
///
/// The App Store address needs the app's numeric Apple ID, which exists
/// once the app is listed in App Store Connect; until then it searches the
/// store for eGrado.
abstract final class AppStores {
  static final appStore = Uri.parse(
    'https://apps.apple.com/ph/search?term=eGrado',
  );

  static final googlePlay = Uri.parse(
    'https://play.google.com/store/apps/details?id=com.maalam.egrado',
  );
}
