import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/data/firestore_collections.dart';
import '../domain/app_config.dart';
import 'app_config_mapper.dart';

/// Reads the remote version policy.
abstract interface class AppConfigRepository {
  /// Live policy; `null` while `appConfig/android` is missing, malformed or
  /// cannot be read (the app then keeps working).
  Stream<AppConfig?> watch();
}

class FirestoreAppConfigRepository implements AppConfigRepository {
  FirestoreAppConfigRepository(this._firestore);

  final FirebaseFirestore _firestore;

  /// Document id of the Android policy.
  static const String androidDoc = 'android';

  @override
  Stream<AppConfig?> watch() => _firestore
      .collection(FirestoreCollections.appConfig)
      .doc(androidDoc)
      .snapshots()
      .map((snapshot) => AppConfigMapper.fromFirestore(snapshot.data()))
      .transform(
        StreamTransformer<AppConfig?, AppConfig?>.fromHandlers(
          handleError: (error, stackTrace, sink) {
            developer.log(
              'Could not read the app config',
              name: 'fbu.app_update',
              error: error,
              stackTrace: stackTrace,
            );
            sink.add(null);
          },
        ),
      );
}
