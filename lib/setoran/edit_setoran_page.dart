import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import '../core/supabase_config.dart';

class EditSetoranPage extends StatefulWidget {
  final Map<String, dynamic> setoran;
  const EditSetoranPage({super.key, required this.setoran});

  @override
  State<EditSetoranPage> createState() => _EditSetoranPageState();
}

class _EditSetoranPageState extends State<EditSetoranPage> {
  final SupabaseClient supabase = SupabaseConfig.client;
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _jumlahController;
  late TextEditingController _lokasiController;
  
  bool isLoading = false;
  int estimasiPoin = 0;
  int estimasiRupiah = 0;

  static const Color primaryGreen = Color(0xFF2D9344);

  @override
  void initState() {
    super.initState();
    _jumlahController = TextEditingController(text: widget.setoran['jumlah_liter'].toString());
    _lokasiController = TextEditingController(text: widget.setoran['lokasi'] ?? '');
    _updateEstimasi(_jumlahController.text);
  }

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

  Future<void> editSetoran() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    try {
      final double jumlahLiter = double.parse(_jumlahController.text);
      final int poin = (jumlahLiter * 10).toInt();
      final int rupiah = poin * 100;

      await supabase.from('jelantah').update({
        'jumlah_liter': jumlahLiter,
        'poin': poin,
        'rupiah': rupiah,
        'lokasi': _lokasiController.text,
      }).eq('id', widget.setoran['id']);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Setoran berhasil diperbarui!'),
            backgroundColor: primaryGreen,
          ),
        );
        Navigator.pop(context, true); 
      }
    } catch (e) {
      debugPrint('Error edit setoran: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal memperbarui data')),
        );
      }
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
        title: const Text('Edit Setoran', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20, horizontal: 25),
            child: Text(
              "Perbarui data setoran Anda jika terjadi kesalahan input.",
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
                      // CARD ESTIMASI (Real-time)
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
                      const Text("Ubah Detail Data", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 15),

                      // INPUT JUMLAH LITER
                      TextFormField(
                        controller: _jumlahController,
                        onChanged: _updateEstimasi,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Jumlah (Liter)',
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
                          labelText: 'Lokasi Setoran',
                          prefixIcon: const Icon(Icons.location_on, color: primaryGreen),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                        ),
                        validator: (value) => (value == null || value.isEmpty) ? 'Lokasi wajib diisi' : null,
                      ),
                      
                      const SizedBox(height: 40),

                      // TOMBOL SIMPAN
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : editSetoran,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryGreen,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 0,
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 20, 
                                  width: 20, 
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                                )
                              : const Text(
                                  'Simpan Perubahan',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                        ),
                      ),
                      
                      // TOMBOL BATAL
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Batal", style: TextStyle(color: Colors.grey)),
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