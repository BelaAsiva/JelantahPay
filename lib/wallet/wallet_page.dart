import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_config.dart';
import 'package:intl/intl.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  final SupabaseClient supabase = SupabaseConfig.client;
  int totalSaldo = 0;
  bool isLoading = true;
  List<Map<String, dynamic>> riwayat = [];

  final _withdrawController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  static const Color primaryGreen = Color(0xFF2D9344);

  @override
  void initState() {
    super.initState();
    fetchWallet();
  }

  String formatCurrency(int amount) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(amount);
  }

  String formatDate(String dateString) {
    final dt = DateTime.parse(dateString).toLocal();
    return DateFormat('dd MMM yyyy, HH:mm').format(dt);
  }

  Future<void> fetchWallet() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final results = await Future.wait([
        supabase.from('jelantah').select().eq('user_id', user.id),
        supabase.from('withdraw').select().eq('user_id', user.id),
      ]);

      final List<dynamic> jelantahResp = results[0];
      final List<dynamic> withdrawResp = results[1];

      int totalSetoran = jelantahResp.fold(0, (sum, item) => sum + (item['rupiah'] as int? ?? 0));
      int totalWithdraw = withdrawResp.fold(0, (sum, item) => sum + (item['jumlah_rupiah'] as int? ?? 0));

      if (mounted) {
        setState(() {
          totalSaldo = totalSetoran - totalWithdraw;
          riwayat = [
            ...jelantahResp.map((e) => {
                  'type': 'setoran',
                  'jumlah': e['rupiah'],
                  'detail': '${e['jumlah_liter']} L - Minyak Jelantah',
                  'created_at': e['created_at'],
                }),
            ...withdrawResp.map((e) => {
                  'type': 'withdraw',
                  'jumlah': e['jumlah_rupiah'],
                  'detail': 'Penarikan Tunai',
                  'created_at': e['created_at'],
                }),
          ];
          riwayat.sort((a, b) => DateTime.parse(b['created_at']).compareTo(DateTime.parse(a['created_at'])));
        });
      }
    } catch (e) {
      debugPrint('Error fetch wallet: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> tarikSaldo() async {
    if (!_formKey.currentState!.validate()) return;

    final String cleanInput = _withdrawController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final int? nominal = int.tryParse(cleanInput);

    if (nominal == null || nominal > totalSaldo) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saldo tidak mencukupi')));
      return;
    }

    setState(() => isLoading = true);
    try {
      final user = supabase.auth.currentUser;
      await supabase.from('withdraw').insert({'user_id': user!.id, 'jumlah_rupiah': nominal});
      _withdrawController.clear();
      await fetchWallet();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Penarikan Berhasil!'), backgroundColor: primaryGreen),
        );
      }
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryGreen,
      appBar: AppBar(
        title: const Text('Dompet Saya', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // TOTAL SALDO CARD 
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
            child: Column(
              children: [
                const Text('TOTAL SALDO ANDA', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1.2)),
                const SizedBox(height: 5),
                Text(formatCurrency(totalSaldo),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white)),
              ],
            ),
          ),

          // CONTAINER PUTIH MELENGKUNG
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FA),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: RefreshIndicator(
                onRefresh: fetchWallet,
                color: primaryGreen,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(25),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // FORM TARIK SALDO
                      const Text("Tarik Saldo", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      Form(
                        key: _formKey,
                        child: Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _withdrawController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.account_balance_wallet, color: primaryGreen),
                                  hintText: "Nominal (Misal: 50000)",
                                  filled: true,
                                  fillColor: Colors.white,
                                  border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                                ),
                                validator: (v) => (v == null || v.isEmpty) ? 'Isi nominal' : null,
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              height: 55,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : tarikSaldo,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryGreen,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                                  elevation: 0,
                                ),
                                child: const Text('TARIK',
                                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 35),
                      const Text('Riwayat Transaksi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),

                      if (riwayat.isEmpty && !isLoading)
                        _buildEmptyState()
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: riwayat.length,
                          itemBuilder: (context, index) {
                            final item = riwayat[index];
                            final bool isWithdraw = item['type'] == 'withdraw';
                            return _buildTransactionItem(item, isWithdraw);
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(Map<String, dynamic> item, bool isWithdraw) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isWithdraw ? Colors.red[50] : Colors.green[50],
            child: Icon(
              isWithdraw ? Icons.north_east_rounded : Icons.south_west_rounded,
              color: isWithdraw ? Colors.red : primaryGreen,
              size: 20,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['detail'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(formatDate(item['created_at']), style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          Text(
            (isWithdraw ? "- " : "+ ") + formatCurrency(item['jumlah']),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isWithdraw ? Colors.red : primaryGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(Icons.receipt_long_rounded, size: 60, color: Colors.grey[300]),
          const SizedBox(height: 10),
          const Text("Belum ada transaksi", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}