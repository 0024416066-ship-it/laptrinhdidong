import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/user_model.dart';

class UserService {
  final auth = FirebaseAuth.instance;
  final users = FirebaseDatabase.instance.ref('users');

  Future<void> register(
    String email,
    String password,
    String fullName,
    String phone,
  ) async {
    final result = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = result.user!;
    try {
      await user.updateDisplayName(fullName);
      final profile = UserModel(
        id: user.uid,
        fullName: fullName,
        email: user.email!,
        phone: phone,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      );
      await users.child(user.uid).set(profile.toMap());
    } catch (_) {
      try {
        await user.delete();
      } finally {
        await auth.signOut();
      }
      rethrow;
    }
  }

  Future<void> signIn(String email, String password) async {
    await auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> resetPassword(String email) =>
      auth.sendPasswordResetEmail(email: email);
  Future<void> signOut() => auth.signOut();

  Future<void> changePassword(String oldPassword, String password) async {
    final user = auth.currentUser!;
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: user.email!, password: oldPassword),
    );
    await user.updatePassword(password);
  }

  Stream<UserModel?> profile(String uid) => users
      .child(uid)
      .onValue
      .map(
        (event) => event.snapshot.exists
            ? UserModel.fromSnapshot(event.snapshot)
            : null,
      );
  Stream<List<UserModel>> getAllUsersStream() => users.onValue.map(
    (event) => event.snapshot.children.map(UserModel.fromSnapshot).toList(),
  );

  Future<void> editProfile(String name, String phone) async {
    final user = auth.currentUser!;
    await users.child(user.uid).update({'fullName': name, 'phone': phone});
    await user.updateDisplayName(name);
  }

  Future<void> updateUserStatus(String uid, String status) =>
      users.child(uid).update({'status': status});
  Future<void> updateRole(String uid, String role) =>
      users.child(uid).update({'role': role});
}

String messageFor(Object e) {
  if (e is FirebaseException) {
    switch (e.code) {
      case 'weak-password':
        return 'Mật khẩu quá yếu.';
      case 'email-already-in-use':
        return 'Email đã được đăng ký.';
      case 'invalid-email':
        return 'Email không hợp lệ.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email hoặc mật khẩu chưa đúng.';
      case 'network-request-failed':
        return 'Không kết nối được Firebase Emulator.';
      case 'too-many-requests':
        return 'Vui lòng thử lại sau.';
      case 'permission-denied':
        return 'Không có quyền thực hiện thao tác.';
      default:
        return 'Firebase báo lỗi ${e.code}.';
    }
  }
  return 'Không thể thực hiện. Hãy kiểm tra kết nối.';
}

String? validPhone(String value) =>
    RegExp(r'^[0-9]{9,12}$').hasMatch(value) ? null : 'Nhập từ 9 đến 12 chữ số';
