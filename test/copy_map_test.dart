import 'dart:io';

void main() {
  final sourceFile = File('C:/Users/PROGRAM/.gemini/antigravity-ide/brain/6dd64e04-9dad-48a5-ae63-ae98219429b1/map_kab_bandung_1781278162797.png');
  final destFile = File('assets/images/map_kab_bandung.png');
  
  if (sourceFile.existsSync()) {
    destFile.parent.createSync(recursive: true);
    sourceFile.copySync(destFile.path);
    print('✅ Image copied successfully!');
  } else {
    print('❌ Source file does not exist at: ${sourceFile.path}');
  }
}
