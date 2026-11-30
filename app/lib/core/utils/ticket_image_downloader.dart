import 'dart:typed_data';

import 'ticket_image_downloader_stub.dart'
    if (dart.library.html) 'ticket_image_downloader_web.dart'
    if (dart.library.io) 'ticket_image_downloader_io.dart';

Future<String> saveTicketQrImage(Uint8List bytes, String ticketNumber) {
  return saveTicketQrImageImpl(bytes, ticketNumber);
}
