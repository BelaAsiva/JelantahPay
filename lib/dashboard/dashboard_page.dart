import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import '../setoran/list_setoran_page.dart';
import '../setoran/add_setoran_page.dart';
import '../wallet/wallet_page.dart';
import '../auth/login_page.dart'; 
import '../core/session.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final supabase = Supabase.instance.client;
  int totalSaldo = 0;
  bool isLoading = true;

  static const Color primaryGreen = Color(0xFF2D9344);

  @override
  void initState() {
    super.initState();
    fetchSaldo();
  }

  Future<void> fetchSaldo() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final results = await Future.wait([
        supabase.from('jelantah').select('rupiah').eq('user_id', user.id),
        supabase.from('withdraw').select('jumlah_rupiah').eq('user_id', user.id),
      ]);

      int totalSetoran = (results[0] as List).fold(0, (sum, item) => sum + (item['rupiah'] as int? ?? 0));
      int totalWithdraw = (results[1] as List).fold(0, (sum, item) => sum + (item['jumlah_rupiah'] as int? ?? 0));

      if (mounted) {
        setState(() => totalSaldo = totalSetoran - totalWithdraw);
      }
    } catch (e) {
      debugPrint('Error fetch saldo: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _navigateTo(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    fetchSaldo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryGreen, 
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // HEADER 
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Halo,", style: TextStyle(color: Colors.white70, fontSize: 14)),
                      Text(
                        supabase.auth.currentUser?.email?.split('@')[0] ?? "User",
                        style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout_rounded, color: Colors.white),
                    onPressed: () => _handleLogout(context),
                  )
                ],
              ),
            ),

            // BODY CONTAINER PUTIH
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F9FA), 
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: RefreshIndicator(
                  onRefresh: fetchSaldo,
                  color: primaryGreen,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 25),
                        
                        // SALDO CARD
                        _buildSaldoCard(),

                        const SizedBox(height: 30),

                        // MENU UTAMA
                        _buildLargeMenu(
                          title: "Setor Jelantah",
                          desc: "Kumpulkan minyak & raih saldo",
                          icon: Icons.eco_rounded,
                          color: primaryGreen,
                          onTap: () => _navigateTo(const AddSetoranPage()),
                        ),
                        
                        const SizedBox(height: 15),
                        
                        Row(
                          children: [
                            Expanded(
                              child: _buildSquareMenu(
                                title: "Riwayat",
                                icon: Icons.history_edu_rounded,
                                color: Colors.blueAccent,
                                onTap: () => _navigateTo(const ListSetoranPage()),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: _buildSquareMenu(
                                title: "Tarik Saldo",
                                icon: Icons.payments_rounded,
                                color: Colors.orange,
                                onTap: () => _navigateTo(const WalletPage()),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 30),

                        // SECTION (UPDATED)
                        _buildTipsSection(),
                        
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaldoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.account_balance_wallet, color: primaryGreen, size: 30),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Saldo Aktif", style: TextStyle(color: Colors.grey, fontSize: 13)),
                isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(
                        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(totalSaldo),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF333333)),
                      ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _navigateTo(const WalletPage()),
            icon: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          )
        ],
      ),
    );
  }

  // WIDGET WAWASAN HIJAU
  Widget _buildTipsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Wawasan Hijau", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.green.shade100),
          ),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, color: primaryGreen, size: 28),
              const SizedBox(width: 15),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 13, color: Color(0xFF2E7D32), height: 1.5),
                    children: [
                      const TextSpan(text: "Minyak jelantah yang kamu setor akan diolah menjadi "),
                      TextSpan(
                        text: "Biodiesel ramah lingkungan ",
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade900),
                      ),
                      const TextSpan(text: "untuk masa depan yang lebih bersih."),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLargeMenu({required String title, required String desc, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(desc, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
              ],
            ),
            const Spacer(),
            const Icon(Icons.add_circle_outline, color: Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildSquareMenu({required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    await supabase.auth.signOut();
    await SessionManager.logout();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()), 
        (route) => false,
      );
    }
  }
}