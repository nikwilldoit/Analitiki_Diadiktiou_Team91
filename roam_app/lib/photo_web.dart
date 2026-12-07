// Flutter web (dart2js). This is only used for optional public destination photos.
// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;
Future<String> fetchText(Uri uri) => html.HttpRequest.getString(uri.toString()).timeout(const Duration(seconds: 9));
