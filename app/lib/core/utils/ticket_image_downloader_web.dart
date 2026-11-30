// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';

Future<String> saveTicketQrImageImpl(Uint8List bytes, String ticketNumber) async {
  final blob = html.Blob([bytes], 'image/png');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final safeName = ticketNumber.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
  final anchor = html.AnchorElement(href: url)
    ..download = 'ticket-$safeName.png'
    ..style.display = 'none';
  html.document.body?.children.add(anchor);
  anchor.click();
  anchor.remove();
  html.Url.revokeObjectUrl(url);
  return 'ticket-$safeName.png';
}
