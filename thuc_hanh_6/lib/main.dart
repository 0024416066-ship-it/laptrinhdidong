import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'services/user_service.dart';
import 'screens/accounts.dart';
import 'screens/profile.dart';
import 'models/user_model.dart';

const local = bool.fromEnvironment('LOCAL_FIREBASE');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (local) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: 'demo-key',
          appId: '1:1234567890:android:1234567890abcdef',
          messagingSenderId: '1234567890',
          projectId: 'demo-thuchanh6',
          databaseURL: 'https://demo-thuchanh6-default-rtdb.firebaseio.com',
        ),
      );
      await FirebaseAuth.instance.useAuthEmulator('127.0.0.1', 9099);
      FirebaseDatabase.instance.useDatabaseEmulator('127.0.0.1', 9000);
    } else {
      await Firebase.initializeApp();
    }
    runApp(const AccountApp());
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Chưa kết nối được Firebase. Kiểm tra cấu hình dự án.'),
          ),
        ),
      ),
    );
  }
}

class AccountApp extends StatelessWidget {
  const AccountApp({super.key});
  @override
  Widget build(BuildContext context) {
    final service = UserService();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: local ? 'Bài 6 - Emulator' : 'Bài 6 - Firebase',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        scaffoldBackgroundColor: const Color(0xfff4f8f8),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: StreamBuilder<User?>(
        stream: service.auth.authStateChanges(),
        builder: (context, state) {
          if (state.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (!state.hasData) return const AccountScreens();
          final uid = state.data!.uid;
          return StreamBuilder<UserModel?>(
            key: ValueKey(uid),
            stream: service.profile(uid),
            builder: (context, snapshot) {
              final profile = snapshot.data;
              if (profile != null &&
                  profile.status == 'Active' &&
                  !snapshot.hasError) {
                return ProfileScreen(user: profile);
              }
              return Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (snapshot.connectionState == ConnectionState.waiting)
                        const CircularProgressIndicator(),
                      Text(
                        snapshot.hasError
                            ? 'Không tải được hồ sơ'
                            : profile == null
                            ? 'Đang chờ hồ sơ người dùng'
                            : 'Tài khoản đã bị khóa',
                      ),
                      TextButton(
                        onPressed: service.signOut,
                        child: const Text('Đăng xuất'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
