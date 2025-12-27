import 'package:firebase_core/firebase_core.dart';

class FirebaseService {
  Future<FirebaseApp> initializeFirebase() async {
    return await Firebase.initializeApp();
  }
}