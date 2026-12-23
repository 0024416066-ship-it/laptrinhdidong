import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'database_service.dart';
import 'user_model.dart';

void main() => runApp(const UserApp());

class UserApp extends StatelessWidget {
  const UserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        scaffoldBackgroundColor: const Color(0xfff4f8f8),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const UserPage(),
    );
  }
}

class UserPage extends StatefulWidget {
  const UserPage({super.key});
  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  final db = DatabaseService.instance;
  late Future<List<UserModel>> users = db.getUsers();

  void reload() => setState(() {
    users = db.getUsers();
  });

  Future<void> openForm([UserModel? user]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => UserForm(user: user),
    );
    if (mounted && saved == true) reload();
  }

  Future<void> remove(UserModel user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa người dùng?'),
        content: Text(user.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await db.deleteUser(user.id);
      if (mounted) reload();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể xóa người dùng.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý người dùng'),
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<UserModel>>(
        future: users,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: reload,
                child: const Text('Không tải được danh sách. Thử lại'),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data!;
          if (list.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: Color(0xffd9f3ed),
                    child: Icon(
                      Icons.people_outline,
                      size: 46,
                      color: Colors.teal,
                    ),
                  ),
                  SizedBox(height: 18),
                  Text(
                    'Chưa có người dùng',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text('Nhấn dấu + để thêm người đầu tiên.'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final user = list[index];
              return Card(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        child: Text(user.name.characters.first.toUpperCase()),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(user.email),
                            Text(
                              '${user.age} tuổi',
                              style: TextStyle(color: Colors.teal.shade800),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Sửa',
                        onPressed: () => openForm(user),
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.teal,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Xóa',
                        onPressed: () => remove(user),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => openForm(),
        tooltip: 'Thêm',
        backgroundColor: Colors.teal.shade800,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class UserForm extends StatefulWidget {
  const UserForm({super.key, this.user});
  final UserModel? user;
  @override
  State<UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<UserForm> {
  final formKey = GlobalKey<FormState>();
  String name = '';
  String email = '';
  int age = 0;
  bool saving = false;
  String? error;

  Future<void> save() async {
    if (saving || !formKey.currentState!.validate()) return;
    formKey.currentState!.save();
    setState(() => saving = true);
    final user = UserModel(
      id: widget.user?.id ?? const Uuid().v4(),
      name: name,
      email: email,
      age: age,
    );
    try {
      if (widget.user == null) {
        await DatabaseService.instance.insertUser(user);
      } else {
        await DatabaseService.instance.editUser(user);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          error = 'Không thể lưu. Vui lòng thử lại.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return PopScope(
      canPop: !saving,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            24,
            20,
            20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  user == null ? 'Thêm người dùng' : 'Sửa người dùng',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  initialValue: user?.name,
                  decoration: const InputDecoration(labelText: 'Họ tên'),
                  validator: (v) => v!.trim().isEmpty ? 'Nhập họ tên' : null,
                  onSaved: (v) => name = v!.trim(),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  initialValue: user?.email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (v) =>
                      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim())
                      ? null
                      : 'Email không hợp lệ',
                  onSaved: (v) => email = v!.trim(),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  initialValue: user?.age.toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Tuổi'),
                  validator: (v) {
                    final number = int.tryParse(v!.trim());
                    return number == null || number < 0 || number > 120
                        ? 'Nhập tuổi từ 0 đến 120'
                        : null;
                  },
                  onSaved: (v) => age = int.parse(v!.trim()),
                ),
                const SizedBox(height: 16),
                if (error != null)
                  Text(error!, style: const TextStyle(color: Colors.red)),
                FilledButton(
                  onPressed: saving ? null : save,
                  child: const Text('Lưu'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
