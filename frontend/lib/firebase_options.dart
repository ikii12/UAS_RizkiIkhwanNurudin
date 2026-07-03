// File ini dikonfigurasi otomatis dari google-services.json
// Project: UAS RizkiIkhwanNurudin
// Project ID: uas-rizkiikhwannurudin

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return android; // Gunakan android sebagai fallback
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCi8C-5gfqkM6696A0sAbzEkv4LM9kqivM',
    appId: '1:640276474009:android:c5718fe00cb5dee0cdf008',
    messagingSenderId: '640276474009',
    projectId: 'uas-rizkiikhwannurudin',
    storageBucket: 'uas-rizkiikhwannurudin.firebasestorage.app',
  );

  // Untuk web - gunakan nilai yang sama dengan android untuk sementara
  // Jika ingin deploy ke web, daftarkan Web App di Firebase Console
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCi8C-5gfqkM6696A0sAbzEkv4LM9kqivM',
    appId: '1:640276474009:android:c5718fe00cb5dee0cdf008',
    messagingSenderId: '640276474009',
    projectId: 'uas-rizkiikhwannurudin',
    storageBucket: 'uas-rizkiikhwannurudin.firebasestorage.app',
    authDomain: 'uas-rizkiikhwannurudin.firebaseapp.com',
  );
}
