import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_config.dart';
import 'edit_setoran_page.dart';

class ListSetoranPage extends StatefulWidget {
  const ListSetoranPage({super.key});

  @override
  State<ListSetoranPage> createState() => _ListSetoranPageState();
}

class _ListSetoranPageState extends State<ListSetoranPage> {
  final SupabaseClient supabase = SupabaseConfig.client;
  bool isLoading = true;
  List<Map<String, dynamic>> setoranList = [];

  // TEMA
  static const Color primaryGreen = Color(0xFF2D9344);

  @override
  void initState() {
    super.initState();
    fetchSetoran();
  }

  Future<void> fetchSetoran() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      final response = await supabase
          .from('jelantah')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      if (mounted) {
        setState(() {
          setoranList = List<Map<String, dynamic>>.from(response);
        });
      }
    } catch (e) {
      debugPrint('Error fetch setoran: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> deleteSetoran(String id) async {
    // KONFIRMASI SEBELUM HAPUS
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Data?"),
        content: const Text("Data setoran ini akan dihapus permanen."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Batal")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Hapus", style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await supabase.from('jelantah').delete().eq('id', id);
        fetchSetoran();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menghapus')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryGreen,
      appBar: AppBar(
        title: const Text('Riwayat Setoran', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFF8F9FA),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: isLoading
                  ? const Center(child: CircularProgressIndicator(color: primaryGreen))
                  : setoranList.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                          itemCount: setoranList.length,
                          itemBuilder: (context, index) {
                            return _buildTransactionCard(setoranList[index]);
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.history_rounded, size: 80, color: Colors.grey[300]),
        const SizedBox(height: 15),
        const Text("Belum ada riwayat setoran", style: TextStyle(color: Colors.grey, fontSize: 16)),
      ],
    );
  }

  Widget _buildTransactionCard(Map<String, dynamic> item) {
    final DateTime date = DateTime.parse(item['created_at']).toLocal();
    final String formattedDate = DateFormat('dd MMM yyyy').format(date);
    final String formattedTime = DateFormat('HH:mm').format(date);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.water_drop_rounded, color: Colors.orange, size: 28),
          ),
          const SizedBox(width: 15),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item['jumlah_liter']} Liter',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  '$formattedDate • $formattedTime',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                Text(
                  '📍 ${item['lokasi'] ?? '-'}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '+${item['poin']} Poin',
                style: const TextStyle(color: primaryGreen, fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => EditSetoranPage(setoran: item)),
                      );
                      if (result == true) fetchSetoran();
                    },
                    child: Icon(Icons.edit_note_rounded, color: Colors.blue[400], size: 24),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => deleteSetoran(item['id']),
                    child: Icon(Icons.delete_outline_rounded, color: Colors.red[300], size: 24),
                  ),
                ],
              )
            ],
          ),
        ],
      ),
    );
  }
}