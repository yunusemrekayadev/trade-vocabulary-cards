import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../features/study/data/catalog_loader.dart';
import '../features/study/data/hive_study_repository.dart';
import '../features/study/domain/study_repository.dart';
import '../features/study/domain/vocabulary.dart';

typedef StudyDependencies = ({
  VocabularyCatalog catalog,
  StudyRepository repository,
});

Future<StudyDependencies> bootstrapStudy() async {
  final catalog = CatalogLoader.parse(
    await rootBundle.loadString('assets/decks.json'),
  );
  final root = await getApplicationSupportDirectory();
  Hive.init(path.join(root.path, 'study'));
  const storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
    ),
  );
  const keyName = 'study_hive_key_v1';
  final stored = await storage.read(key: keyName);
  final List<int> key;
  if (stored == null) {
    if (await Hive.boxExists(HiveStudyRepository.boxName)) {
      throw const StudyStoreException(StudyIssue.storage);
    }
    key = Hive.generateSecureKey();
    await storage.write(key: keyName, value: base64UrlEncode(key));
  } else {
    key = base64Url.decode(stored);
    if (key.length != 32) {
      throw const StudyStoreException(StudyIssue.invalidData);
    }
  }
  final box = await Hive.openBox<Map<dynamic, dynamic>>(
    HiveStudyRepository.boxName,
    encryptionCipher: HiveAesCipher(key),
    crashRecovery: false,
  );
  return (catalog: catalog, repository: HiveStudyRepository(box));
}
