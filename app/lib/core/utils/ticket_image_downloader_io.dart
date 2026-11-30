import 'dart:io';
import 'dart:typed_data';

Future<String> saveTicketQrImageImpl(Uint8List bytes, String ticketNumber) async {
  final safeName = ticketNumber.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
  final fileName = 'ticket-$safeName.png';

  Directory directory;
  if (Platform.isWindows) {
    final userProfile = Platform.environment['USERPROFILE'];
    directory = userProfile == null
        ? Directory.systemTemp
        : Directory('$userProfile${Platform.pathSeparator}Downloads');
  } else if (Platform.isAndroid) {
    directory = Directory('/storage/emulated/0/Download');
  } else if (Platform.isIOS) {
    directory = Directory.current;
  } else {
    directory = Directory.systemTemp;
  }

  if (!await directory.exists()) {
    await directory.create(recursive: true);
  }

  final file = File('${directory.path}${Platform.pathSeparator}$fileName');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}
