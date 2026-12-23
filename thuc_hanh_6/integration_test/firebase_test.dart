import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:thuchanh6/main.dart' as app;
import 'package:thuchanh6/services/user_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:uuid/uuid.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Firebase Emulator - tài khoản và phân quyền', (tester) async {
    if (!app.local) fail('LOCAL_FIREBASE=true');
    await app.main();
    expect(Firebase.app().options.projectId, 'demo-thuchanh6');
    final service = UserService();
    await service.signOut();
    const adminEmail = String.fromEnvironment('TEST_ADMIN_EMAIL');
    const adminPassword = String.fromEnvironment('TEST_ADMIN_PASSWORD');
    if (adminEmail.isEmpty || adminPassword.isEmpty) {
      fail('Cần cấu hình TEST_ADMIN_EMAIL và TEST_ADMIN_PASSWORD cho Emulator.');
    }
    final password = const Uuid().v4();
    final newPassword = const Uuid().v4();
    final email = '${const Uuid().v4()}@example.com';
    await service.register(email, password, 'An', '0901234567');
    final uid = service.auth.currentUser!.uid;
    expect((await service.profile(uid).first)?.role, 'User');
    await service.editProfile('An Nguyễn', '0901234568');
    await service.changePassword(password, newPassword);
    await expectLater(
      service.updateRole(uid, 'Admin'),
      throwsA(isA<FirebaseException>()),
    );
    await service.signOut();
    await service.signIn(adminEmail, adminPassword);
    final list = await service.getAllUsersStream().first;
    expect(list.singleWhere((u) => u.id == uid).fullName, 'An Nguyễn');
    await service.updateRole(uid, 'Admin');
    await service.updateRole(uid, 'User');
    await service.updateUserStatus(uid, 'Blocked');
    await service.signOut();
    await service.signIn(email, newPassword);
    expect((await service.profile(uid).first)?.status, 'Blocked');
    await expectLater(
      service.editProfile('Test', '0901234569'),
      throwsA(isA<FirebaseException>()),
    );
    await service.signOut();
    await tester.pump();
  });
}
