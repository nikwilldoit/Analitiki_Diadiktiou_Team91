import 'dart:convert';
import 'dart:io';
Future<String> fetchText(Uri uri) async {
  final client=HttpClient()..connectionTimeout=const Duration(seconds:7)..userAgent='ROAM-University-Prototype/2.0 (educational destination photo viewer)';
  try {
    final request=await client.getUrl(uri).timeout(const Duration(seconds:8));
    final response=await request.close().timeout(const Duration(seconds:8));
    if(response.statusCode!=200) throw HttpException('Photo service returned ${response.statusCode}');
    return await response.transform(utf8.decoder).join().timeout(const Duration(seconds:8));
  } finally {client.close(force:true);}
}
