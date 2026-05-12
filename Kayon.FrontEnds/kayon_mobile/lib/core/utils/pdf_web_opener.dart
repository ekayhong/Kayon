import 'pdf_web_opener_stub.dart'
    if (dart.library.html) 'pdf_web_opener_web.dart';

Future<void> openPdfBytesOnWeb(List<int> bytes, String fileName) {
  return openPdfBytesOnWebImpl(bytes, fileName);
}
