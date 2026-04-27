import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // 🔥 WAJIB untuk formatter
import '../models/siswa.dart';
import '../services/api_service.dart';

class FormScreen extends StatefulWidget {
  final Siswa? siswa;

  const FormScreen({super.key, this.siswa});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _namaCtrl;
  late TextEditingController _kelasCtrl;
  late TextEditingController _nisCtrl;
  bool _isLoading = false;

  bool get isEdit => widget.siswa != null;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.siswa?.nama ?? '');
    _kelasCtrl = TextEditingController(text: widget.siswa?.kelas ?? '');
    _nisCtrl = TextEditingController(text: widget.siswa?.nis ?? '');
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _kelasCtrl.dispose();
    _nisCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final siswa = Siswa(
      nama: _namaCtrl.text.trim(),
      kelas: _kelasCtrl.text.trim(),
      nis: _nisCtrl.text.trim(),
    );

    try {
      if (isEdit) {
        await ApiService.updateSiswa(widget.siswa!.id!, siswa);
        _showSnackbar('Data berhasil diperbarui!', Colors.green);
      } else {
        await ApiService.addSiswa(siswa);
        _showSnackbar('Data berhasil ditambahkan!', Colors.green);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      _showSnackbar('Error: $e', Colors.red);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackbar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2EAE0),
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Siswa' : 'Tambah Siswa'),
        centerTitle: true,
        backgroundColor: const Color(0xFFB4D3D9),
        foregroundColor: const Color(0xFFF2EAE0),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 12),
              _buildCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Nama Lengkap'),
                    _buildTextField(
                      controller: _namaCtrl,
                      hint: 'Contoh: Budi Santoso',
                      icon: Icons.person_outline,
                      validator: (v) =>
                          v!.isEmpty ? 'Nama tidak boleh kosong' : null,
                    ),

                    const SizedBox(height: 20),
                    _buildLabel('Kelas'),
                    _buildTextField(
                      controller: _kelasCtrl,
                      hint: 'Contoh: X RPL 1',
                      icon: Icons.class_outlined,
                      validator: (v) =>
                          v!.isEmpty ? 'Kelas tidak boleh kosong' : null,
                    ),

                    const SizedBox(height: 20),
                    _buildLabel('NIS'),
                    _buildTextField(
                      controller: _nisCtrl,
                      hint: 'Contoh: 2024001',
                      icon: Icons.badge_outlined,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9]')),
                        LengthLimitingTextInputFormatter(10), // opsional
                      ],
                      validator: (v) =>
                          v!.isEmpty ? 'NIS tidak boleh kosong' : null,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB4D3D9),
                    foregroundColor: const Color(0xFFF2EAE0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            color: Color(0xFFF2EAE0),
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          isEdit ? 'Simpan Perubahan' : 'Tambah Siswa',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF2EAE0),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: Color(0xFF374151),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters, // 🔥 tambahan
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      inputFormatters: inputFormatters, // 🔥 dipakai di sini
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: const Color.fromARGB(255, 255, 255, 255)),
        prefixIcon: Icon(icon, color: const Color(0xFFB4D3D9), size: 20),
        filled: true,
        fillColor: const Color(0xFFF2EAE0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFB4D3D9), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}