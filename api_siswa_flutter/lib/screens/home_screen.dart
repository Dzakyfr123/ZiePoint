import 'package:flutter/material.dart';
import '../models/siswa.dart';
import '../services/api_service.dart';
import 'form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Siswa> _listSiswa = [];
  List<Siswa> _filtered = [];
  bool _isLoading = true;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await ApiService.getSiswa();
      setState(() {
        _listSiswa = data;
        _filtered = data;
      });
    } catch (e) {
      _showSnackbar('Gagal memuat data: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _search(String query) {
    setState(() {
      _filtered = _listSiswa
          .where((s) =>
              s.nama.toLowerCase().contains(query.toLowerCase()) ||
              s.kelas.toLowerCase().contains(query.toLowerCase()) ||
              s.nis.contains(query))
          .toList();
    });
  }

  Future<void> _delete(Siswa siswa) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Siswa',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Yakin ingin menghapus data "${siswa.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style:
                ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child:
                const Text('Hapus', style: TextStyle(color: Color.fromARGB(255, 255, 255, 255))),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiService.deleteSiswa(siswa.id!);
        _showSnackbar('Data "${siswa.nama}" dihapus', Colors.orange);
        _loadData();
      } catch (e) {
        _showSnackbar('Gagal menghapus: $e', Colors.red);
      }
    }
  }

  Future<void> _navigateToForm({Siswa? siswa}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormScreen(siswa: siswa)),
    );
    if (result == true) _loadData();
  }

  void _showSnackbar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        title: const Text(
          'Data Siswa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFB4D3D9),
        foregroundColor: Color.fromARGB(255, 255, 255, 255),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          // 🔥 HEADER LEBIH PENDEK + SEARCH NAIK
          AspectRatio(
            aspectRatio: 16 / 5,
            child: Container(
              color: const Color(0xFFB4D3D9),
              child: Container(
                margin: const EdgeInsets.only(top: 40),
                decoration: const BoxDecoration(
                  color: Color.fromARGB(255, 255, 255, 255),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(28),
                    topRight: Radius.circular(28),
                  ),
                ),
                padding:
                    const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: _search,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 30,
                        horizontal: 16
                      ),
                      hintText: 'Cari nama, kelas, atau NIS...',
                      hintStyle: TextStyle(fontSize: 15),
                      prefixIcon: const Icon(Icons.search,
                          color: Color(0xFFB4D3D9)),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                _search('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Color.fromARGB(255, 255, 255, 255),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Info jumlah data
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  '${_filtered.length} siswa ditemukan',
                  style: TextStyle(color: Colors.grey.shade600,
                  fontSize: 18),
                ),
              ],
            ),
          ),

          // LIST
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                        color: Color(0xFFB4D3D9)))
                : _filtered.isEmpty
                    ? const Center(
                        child: Text('Belum ada data siswa',style: TextStyle(fontSize: 20),))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(
                            16, 0, 16, 100),
                        itemCount: _filtered.length,
                        itemBuilder: (ctx, i) =>
                            _buildCard(_filtered[i], i),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToForm(),
        backgroundColor: const Color(0xFFB4D3D9),
        foregroundColor: Color.fromARGB(255, 255, 255, 255),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Siswa'),
      ),
    );
  }

  Widget _buildCard(Siswa siswa, int index) {
    final colors = [
      const Color(0xFFB4D3D9),
      const Color(0xFF8B5CF6),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFFEF4444),
    ];
    final color = colors[index % colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Color.fromARGB(255, 255, 255, 255),
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Text(
            siswa.nama.isNotEmpty
                ? siswa.nama[0].toUpperCase()
                : '?',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(siswa.nama),
        subtitle: Text('${siswa.kelas} • ${siswa.nis}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined,
                  color: Color(0xFFB4D3D9)),
              onPressed: () =>
                  _navigateToForm(siswa: siswa),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  color: Colors.red),
              onPressed: () => _delete(siswa),
            ),
          ],
        ),
      ),
    );
  }
}