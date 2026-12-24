import 'dart:io';

String readMessagesFile(String path) => File(path).readAsStringSync();
