import 'package:flutter/material.dart';
import 'login_email_page.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2D9344), 
      body: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            children: [
              // ILUSTRASI ATAS DENGAN LENGKUNGAN (Custom Clipping)
              Stack(
                alignment: Alignment.bottomCenter,
                clipBehavior: Clip.none, // Agar logo bisa keluar sedikit dari batas lengkungan
                children: [
                  ClipPath(
                    clipper: CurveClipper(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.3,
                      width: double.infinity,
                      child: Image.asset(
                        'assets/images/illustration.png',
                        fit: BoxFit.cover,
                        // MENGAMBIL BAGIAN BAWAH GAMBAR
                        alignment: Alignment.bottomCenter, 
                      ),
                    ),
                  ),
                  // LOGO BOX (Diletakkan di Stack agar posisinya pas di tengah lengkungan)
                  Positioned(
                    bottom: -35, 
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          )
                        ],
                      ),
                      child: Image.asset(
                        'assets/images/logo.png',
                        height: 90,
                        width: 90,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 50), 

              // KONTEN TEKS & TOMBOL
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    children: [
                      const Text(
                        "Jelantah Pay",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Ubah Jelantah Jadi Rupiah",
                        style: TextStyle(fontSize: 15, color: Colors.grey),
                      ),
                      const SizedBox(height: 40),

                      // TOMBOL SOSIAL MEDIA
                      _socialButton(
                        icon: Icons.facebook,
                        label: "Continue with Facebook",
                        color: const Color(0xFF3B5998),
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),
                      _socialButton(
                        icon: Icons.g_mobiledata, 
                        label: "Continue with Google",
                        color: Colors.white,
                        textColor: Colors.black,
                        showBorder: true,
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),
                      _socialButton(
                        icon: Icons.apple,
                        label: "Continue with Apple",
                        color: Colors.black,
                        onTap: () {},
                      ),

                      const Spacer(),
                      
                      // TOMBOL USE EMAIL
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginEmailPage()),
                          );
                        },
                        child: const Text(
                          "Or Use Email",
                          style: TextStyle(
                            color: Color(0xFF2D9344), 
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _socialButton({
    required IconData icon,
    required String label,
    required Color color,
    Color textColor = Colors.white,
    bool showBorder = false,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: showBorder ? const BorderSide(color: Color(0xFFE0E0E0)) : BorderSide.none,
          ),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 28),
        label: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      ),
    );
  }
}

// Custom Clipper untuk membuat lengkungan ke dalam (cekung) di bagian bawah gambar
class CurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
        size.width / 2, size.height + 20, size.width, size.height - 40);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}