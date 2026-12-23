import 'package:material_ui/material_ui.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/user_model.dart';
import '../services/user_service.dart';

class ProfileScreen extends StatelessWidget {
  final UserModel user;
  const ProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final service = UserService();
    final admin = user.role == 'Admin';
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ cá nhân'),
        actions: [
          IconButton(
            tooltip: 'Đăng xuất',
            onPressed: service.signOut,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Card(
                color: Colors.teal.shade800,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 35,
                        child: Icon(Icons.person_outline, size: 40),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        user.fullName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 23,
                        ),
                      ),
                      Text(
                        admin ? 'Quản trị viên' : 'Người dùng',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              StreamBuilder<DatabaseEvent>(
                stream: FirebaseDatabase.instance
                    .ref('.info/connected')
                    .onValue,
                builder: (context, s) {
                  final online = s.data?.snapshot.value == true;
                  return ListTile(
                    leading: Icon(
                      Icons.circle,
                      size: 12,
                      color: online ? Colors.teal : Colors.orange,
                    ),
                    title: Text(online ? 'Đã kết nối' : 'Đang kết nối lại…'),
                  );
                },
              ),
              Card(
                color: Colors.white,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.mail_outline),
                      title: Text(user.email),
                    ),
                    ListTile(
                      leading: const Icon(Icons.phone_outlined),
                      title: Text(user.phone),
                    ),
                    ListTile(
                      leading: const Icon(Icons.calendar_today_outlined),
                      title: Text(
                        'Ngày tạo ${user.createdAt.split("T").first}',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (admin)
                FilledButton.icon(
                  icon: const Icon(Icons.groups),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const UserManagementScreen(),
                    ),
                  ),
                  label: const Text('Quản lý người dùng'),
                ),
              OutlinedButton(
                onPressed: () => edit(context, false),
                child: const Text('Sửa hồ sơ'),
              ),
              TextButton(
                onPressed: () => edit(context, true),
                child: const Text('Đổi mật khẩu'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> edit(BuildContext context, bool password) async {
    final service = UserService();
    final key = GlobalKey<FormState>();
    String first = password ? '' : user.fullName,
        second = password ? '' : user.phone;
    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(password ? 'Đổi mật khẩu' : 'Sửa hồ sơ'),
        content: SingleChildScrollView(
          child: Form(
            key: key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: first,
                  obscureText: password,
                  decoration: InputDecoration(
                    labelText: password ? 'Mật khẩu hiện tại' : 'Họ tên',
                  ),
                  onChanged: (v) => first = password ? v : v.trim(),
                  validator: (_) =>
                      first.isEmpty || (!password && first.length > 80)
                      ? 'Kiểm tra thông tin'
                      : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  initialValue: second,
                  obscureText: password,
                  decoration: InputDecoration(
                    labelText: password ? 'Mật khẩu mới' : 'Số điện thoại',
                  ),
                  onChanged: (v) => second = password ? v : v.trim(),
                  validator: (_) => password
                      ? (second.length < 6 ? 'Cần ít nhất 6 ký tự' : null)
                      : validPhone(second),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    if (save != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (password) {
        await service.changePassword(first, second);
      } else {
        await service.editProfile(first, second);
      }
      messenger.showSnackBar(const SnackBar(content: Text('Đã cập nhật')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(messageFor(e))));
    }
  }
}

class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = UserService();
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý người dùng')),
      body: StreamBuilder<List<UserModel>>(
        stream: service.getAllUsersStream(),
        builder: (context, s) {
          if (s.hasError) {
            return const Center(child: Text('Không thể xem danh sách.'));
          }
          if (!s.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = s.data!;
          if (list.isEmpty) return const Center(child: Text('Danh sách trống'));
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final u = list[i];
              final blocked = u.status == 'Blocked';
              final admin = u.role == 'Admin';
              return Card(
                color: Colors.white,
                child: ListTile(
                  title: Text(u.fullName),
                  subtitle: Text(
                    '${u.email}\n${u.role} · ${blocked ? "Đã khóa" : "Hoạt động"}',
                  ),
                  trailing: u.id == service.auth.currentUser?.uid
                      ? null
                      : PopupMenuButton<String>(
                          onSelected: (choice) async {
                            try {
                              if (choice == 'role') {
                                await service.updateRole(
                                  u.id,
                                  admin ? 'User' : 'Admin',
                                );
                              } else {
                                await service.updateUserStatus(
                                  u.id,
                                  blocked ? 'Active' : 'Blocked',
                                );
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(messageFor(e))),
                                );
                              }
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'role',
                              child: Text(
                                admin ? 'Chuyển thành User' : 'Cấp quyền Admin',
                              ),
                            ),
                            PopupMenuItem(
                              value: 'status',
                              child: Text(
                                blocked ? 'Mở khóa' : 'Khóa tài khoản',
                              ),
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
