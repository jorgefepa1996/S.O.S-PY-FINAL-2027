import 'package:flutter_test/flutter_test.dart';
import 'package:panic_button_flutter/firebase_options.dart';

void main() {
  test('Android Firebase options match the registered Firebase project', () {
    final options = DefaultFirebaseOptions.android;

    expect(options.projectId, 'sos-py-final-2027');
    expect(options.messagingSenderId, '511094344664');
    expect(options.appId, '1:511094344664:android:44302b64640264addac0ad');
    expect(options.storageBucket, 'sos-py-final-2027.firebasestorage.app');
  });
}
