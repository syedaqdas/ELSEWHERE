import 'dart:io';

import 'package:elsewhere/firebase_options.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Standalone production security & isolation audit', () {
    test('AppBackendConfig explicitly disables remote backend', () {
      expect(AppBackendConfig.onlineBackendEnabled, isFalse);
    });

    test('pubspec.yaml contains no cloud backend SDK dependencies', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, isNot(contains('firebase_core')));
      expect(pubspec, isNot(contains('firebase_auth')));
      expect(pubspec, isNot(contains('cloud_firestore')));
      expect(pubspec, isNot(contains('firebase_storage')));
      expect(pubspec, isNot(contains('firebase_messaging')));
    });

    test('lib/ contains zero cloud SDK imports', () {
      final dartFiles = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));

      for (final file in dartFiles) {
        final content = file.readAsStringSync();
        expect(
          content,
          isNot(contains('package:firebase_')),
          reason: 'Found cloud SDK import in ${file.path}',
        );
        expect(
          content,
          isNot(contains('package:cloud_firestore')),
          reason: 'Found cloud database import in ${file.path}',
        );
      }
    });

    test(
      'AndroidManifest enforces minimal permissions, HTTPS-only, and backup off',
      () {
        final manifest = File(
          'android/app/src/main/AndroidManifest.xml',
        ).readAsStringSync();
        expect(manifest, contains('android:label="ELSEWHERE"'));
        expect(manifest, contains('android:allowBackup="false"'));
        expect(manifest, contains('android:fullBackupContent="false"'));
        expect(manifest, contains('android:usesCleartextTraffic="false"'));
        expect(manifest, contains('android.permission.INTERNET'));
        expect(manifest, isNot(contains('ACCESS_NETWORK_STATE')));
        expect(manifest, isNot(contains('READ_EXTERNAL_STORAGE')));
        expect(manifest, isNot(contains('CAMERA')));
        expect(manifest, isNot(contains('android:scheme="http"')));
      },
    );

    test(
      'Gradle enforces com.elsewhere.app, R8 minification, and strict release signing',
      () {
        final gradle = File('android/app/build.gradle.kts').readAsStringSync();
        expect(gradle, contains('applicationId = "com.elsewhere.app"'));
        expect(gradle, contains('namespace = "com.elsewhere.app"'));
        expect(gradle, contains('isMinifyEnabled = true'));
        expect(gradle, contains('isShrinkResources = true'));
        expect(gradle, isNot(contains('signingConfigs.getByName("debug")')));
      },
    );

    test(
      '.gitignore excludes keystores, key.properties, env files, and APKs',
      () {
        final gitignore = File('.gitignore').readAsStringSync();
        expect(gitignore, contains('android/elsewhere-release.jks'));
        expect(gitignore, contains('android/key.properties'));
        expect(gitignore, contains('*.jks'));
        expect(gitignore, contains('*.keystore'));
        expect(gitignore, contains('*.p12'));
        expect(gitignore, contains('.env'));
        expect(gitignore, contains('*.apk'));
      },
    );

    test('lib/ contains zero print() statements', () {
      final dartFiles = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'));
      final printCall = RegExp(r'\bprint\s*\(');
      for (final file in dartFiles) {
        expect(
          printCall.hasMatch(file.readAsStringSync()),
          isFalse,
          reason: 'Found print() in ${file.path}',
        );
      }
    });
  });
}
