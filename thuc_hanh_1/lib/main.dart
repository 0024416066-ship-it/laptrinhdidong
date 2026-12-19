import 'package:material_ui/material_ui.dart';

void main() => runApp(const ProfileApp());

class ProfileApp extends StatelessWidget {
  const ProfileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Hồ sơ cá nhân',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF087E80)),
        scaffoldBackgroundColor: const Color(0xFFF1F5F5),
        useMaterial3: true,
      ),
      home: const ProfilePage(),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const email = 'votranthanhphuc@gmail.com';

  void showContact(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.alternate_email),
        title: const Text('Thông tin liên hệ'),
        content: const Text(email),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thực hành 01'),
        centerTitle: false,
        backgroundColor: const Color(0xFFF1F5F5),
        foregroundColor: const Color(0xFF173A40),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x26154146),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const ProfileCover(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 66),
                          const Text(
                            'Võ Trần Thanh Phúc',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF173A40),
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Sinh viên ngành Công nghệ thông tin',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF536C70),
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Divider(height: 1, color: Color(0xFFDCE7E7)),
                          const SizedBox(height: 18),
                          const Text(
                            'THÔNG TIN CÁ NHÂN',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.3,
                              color: Color(0xFF537377),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const ProfileDetail(
                            icon: Icons.school_outlined,
                            label: 'Bậc học',
                            value: 'Đại học · Năm 3',
                          ),
                          const SizedBox(height: 12),
                          const ProfileDetail(
                            icon: Icons.code,
                            label: 'Lĩnh vực',
                            value: 'Lập trình di động',
                          ),
                          const SizedBox(height: 12),
                          const ProfileDetail(
                            icon: Icons.location_on_outlined,
                            label: 'Khu vực',
                            value: 'Việt Nam',
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF087E80),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () => showContact(context),
                              icon: const Icon(Icons.mail_outline),
                              label: const Text('Xem liên hệ'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ProfileCover extends StatelessWidget {
  const ProfileCover({super.key});

  static const avatarUrl =
      'https://th.bing.com/th/id/R.4f37029d0a5b7e2c3c6644ab6fbc454c'
      '?rik=vN5Qb8%2fSDKiz8A&pid=ImgRaw&r=0';

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 146,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF075A63), Color(0xFF18A69A)],
                ),
              ),
              child: CustomPaint(painter: CoverPattern()),
            ),
          ),
          const Positioned(
            top: 20,
            left: 20,
            child: Text(
              'HỒ SƠ SINH VIÊN',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
          ),
          Positioned(
            bottom: -53,
            child: Container(
              width: 106,
              height: 106,
              padding: const EdgeInsets.all(5),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Color(0x330D4A50), blurRadius: 10),
                ],
              ),
              child: ClipOval(
                child: Image.network(
                  avatarUrl,
                  fit: BoxFit.cover,
                  frameBuilder:
                      (context, child, frame, wasSynchronouslyLoaded) {
                        if (wasSynchronouslyLoaded || frame != null) {
                          return child;
                        }
                        return const Image(
                          image: AssetImage('assets/avatar.jpg'),
                          fit: BoxFit.cover,
                        );
                      },
                  errorBuilder: (context, error, stackTrace) => const Image(
                    image: AssetImage('assets/avatar.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CoverPattern extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x22FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = 0; i < 6; i++) {
      canvas.drawCircle(
        Offset(size.width * 0.92, size.height * 0.8),
        34.0 + i * 18,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CoverPattern oldDelegate) => false;
}

class ProfileDetail extends StatelessWidget {
  const ProfileDetail({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFE4F3F0),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 21, color: const Color(0xFF087E80)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Color(0xFF597477)),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF173A40),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
