import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const PracticeTwoApp());
}

class PracticeTwoApp extends StatelessWidget {
  const PracticeTwoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Bài thực hành 2',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  void _selectDrawerItem(String title) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Đã chọn $title')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomePage(),
      const SimplePage(icon: Icons.search, title: 'Tìm kiếm'),
      const SimplePage(icon: Icons.camera_alt, title: 'Chụp ảnh'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Võ Trần Thanh Phúc'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              accountName: Text('Võ Trần Thanh Phúc'),
              accountEmail: Text('votranthanhphuc@gmail.com'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text('VP'),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.mail_outline),
              title: const Text('Hộp thư'),
              onTap: () => _selectDrawerItem('Hộp thư'),
            ),
            ListTile(
              leading: const Icon(Icons.inbox_outlined),
              title: const Text('Chính'),
              onTap: () => _selectDrawerItem('Chính'),
            ),
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: const Text('Mạng xã hội'),
              onTap: () => _selectDrawerItem('Mạng xã hội'),
            ),
            ListTile(
              leading: const Icon(Icons.local_offer_outlined),
              title: const Text('Khuyến mãi'),
              onTap: () => _selectDrawerItem('Khuyến mãi'),
            ),
          ],
        ),
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Trang chủ'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Tìm kiếm'),
          BottomNavigationBarItem(
            icon: Icon(Icons.camera_alt),
            label: 'Chụp ảnh',
          ),
        ],
      ),
    );
  }
}

class SimplePage extends StatelessWidget {
  const SimplePage({required this.icon, required this.title, super.key});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 72, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _formKey = GlobalKey<FormState>();
  final _familyNameController = TextEditingController();
  final _givenNameController = TextEditingController();
  final _birthDateController = TextEditingController();
  String? _gender;
  DateTime? _birthDate;
  double _age = 18;

  @override
  void dispose() {
    _familyNameController.dispose();
    _givenNameController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().length <= 3) {
      return 'Nhập ít nhất 4 ký tự.';
    }
    return null;
  }

  Future<void> _pickBirthDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2005),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (selectedDate != null) {
      setState(() {
        _birthDate = selectedDate;
        _birthDateController.text =
            '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_gender == null || _birthDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn giới tính và ngày sinh.')),
      );
      return;
    }

    final fullName =
        '${_familyNameController.text.trim()} ${_givenNameController.text.trim()}';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Chúc mừng'),
        content: Text('Đã lưu thông tin của $fullName.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _familyNameController.clear();
      _givenNameController.clear();
      _birthDateController.clear();
      _birthDate = null;
      _gender = null;
      _age = 18;
    });
    _formKey.currentState!.reset();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Phương tiện di chuyển',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.directions_car), text: 'Ô tô'),
              Tab(icon: Icon(Icons.train), text: 'Tàu hỏa'),
              Tab(icon: Icon(Icons.directions_bike), text: 'Xe đạp'),
            ],
          ),
          SizedBox(
            height: 126,
            child: TabBarView(
              children: [
                _VehicleTab(icon: Icons.directions_car, title: 'Ô tô'),
                _VehicleTab(icon: Icons.train, title: 'Tàu hỏa'),
                _VehicleTab(icon: Icons.directions_bike, title: 'Xe đạp'),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Thông tin người dùng',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _familyNameController,
                            decoration: const InputDecoration(
                              labelText: 'Họ',
                              border: OutlineInputBorder(),
                            ),
                            validator: _validateName,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _givenNameController,
                            decoration: const InputDecoration(
                              labelText: 'Tên',
                              border: OutlineInputBorder(),
                            ),
                            validator: _validateName,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text('Giới tính'),
                    RadioGroup<String>(
                      groupValue: _gender,
                      onChanged: (value) => setState(() => _gender = value),
                      child: const Row(
                        children: [
                          Expanded(
                            child: RadioListTile<String>(
                              value: 'Nam',
                              title: Text('Nam'),
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                            ),
                          ),
                          Expanded(
                            child: RadioListTile<String>(
                              value: 'Nữ',
                              title: Text('Nữ'),
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Độ tuổi'),
                        Text('${_age.round()} tuổi'),
                      ],
                    ),
                    Slider(
                      value: _age,
                      min: 0,
                      max: 100,
                      divisions: 100,
                      label: '${_age.round()}',
                      onChanged: (value) => setState(() => _age = value),
                    ),
                    TextFormField(
                      controller: _birthDateController,
                      readOnly: true,
                      onTap: _pickBirthDate,
                      decoration: const InputDecoration(
                        labelText: 'Ngày sinh',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      validator: (_) => _birthDate == null
                          ? 'Vui lòng chọn ngày sinh.'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submitForm,
                        child: const Text('Gửi thông tin'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleTab extends StatelessWidget {
  const _VehicleTab({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 4),
          Text(title),
        ],
      ),
    );
  }
}
