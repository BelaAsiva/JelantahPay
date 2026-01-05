import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_config.dart';
import 'package:intl/intl.dart';

class AddSetoranPage extends StatefulWidget {
  const AddSetoranPage({super.key});

  @override
  State<AddSetoranPage> createState() => _AddSetoranPageState();
}

class _AddSetoranPageState extends State<AddSetoranPage> {
  final SupabaseClient supabase = SupabaseConfig.client;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _jumlahController = TextEditingController();
  final TextEditingController _lokasiController = TextEditingController();

  bool isLoading = false;
  int estimasiPoin = 0;
  int estimasiRupiah = 0;

  static const Color primaryGreen = Color(0xFF2D9344);

  // 🔹 LOGIKA KONVERSI
  void _updateEstimasi(String value) {
    final double? liter = double.tryParse(value);
    if (liter != null) {
      setState(() {
        estimasiPoin = (liter * 10).toInt();
        estimasiRupiah = estimasiPoin * 100;
      });
    } else {
      setState(() {
        estimasiPoin = 0;
        estimasiRupiah = 0;
      });
    }
  }

  Future<void> addSetoran() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final double jumlahLiter = double.parse(_jumlahController.text);
      final int poin = (jumlahLiter * 10).toInt();
      final int rupiah = poin * 100;

      await supabase.from('jelantah').insert({
        'user_id': user.id,
        'jumlah_liter': jumlahLiter,
        'poin': poin,
        'rupiah': rupiah,
        'lokasi': _lokasiController.text,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Setoran berhasil ditambahkan!'),
            backgroundColor: primaryGreen,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Error add setoran: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menambahkan setoran')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    _jumlahController.dispose();
    _lokasiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryGreen,
      appBar: AppBar(
        title: const Text('Setor Jelantah', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Header Info singkat
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20, horizontal: 25),
            child: Text(
              "Masukkan jumlah minyak jelantah yang akan Anda setorkan hari ini.",
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FA),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(25),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // CARD ESTIMASI (SELARAS DENGAN SALDO CARD)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            )
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildEstimasiItem(Icons.stars_rounded, "Poin", estimasiPoin.toString()),
                            Container(width: 1, height: 40, color: Colors.grey[200]),
                            _buildEstimasiItem(
                              Icons.payments_rounded, 
                              "Rupiah", 
                              NumberFormat.currency(locale: 'id_ID', symbol: 'Rp', decimalDigits: 0).format(estimasiRupiah)
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 30),
                      const Text("Detail Setoran", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 15),

                      // INPUT JUMLAH LITER
                      TextFormField(
                        controller: _jumlahController,
                        onChanged: _updateEstimasi,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Jumlah (Liter)',
                          hintText: 'Contoh: 1.5',
                          prefixIcon: const Icon(Icons.opacity, color: primaryGreen),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                        ),
                        validator: (value) => (value == null || value.isEmpty) ? 'Masukkan jumlah liter' : null,
                      ),
                      
                      const SizedBox(height: 20),

                      // INPUT LOKASI
                      TextFormField(
                        controller: _lokasiController,
                        decoration: InputDecoration(
                          labelText: 'Lokasi Penjemputan / Setoran',
                          hintText: 'Contoh: Rumah atau Nama Bank Sampah',
                          prefixIcon: const Icon(Icons.location_on, color: primaryGreen),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                        ),
                        validator: (value) => (value == null || value.isEmpty) ? 'Lokasi wajib diisi' : null,
                      ),
                      
                      const SizedBox(height: 40),

                      // TOMBOL TAMBAH
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : addSetoran,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 0,
                          ),
                          child: isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text(
                                  'Konfirmasi Setoran',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                        ),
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

  Widget _buildEstimasiItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: primaryGreen, size: 28),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF333333))),
      ],
    );
  }
}