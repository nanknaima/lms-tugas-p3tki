import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/api_client.dart';
import '../../models/user.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/murid_app_bar.dart';
import '../auth/auth_controller.dart';

const _maxAvatarBytes = 2 * 1024 * 1024; // 2MB — samakan dengan batas backend (ProfileController: max:2048 KB).

/// "Kelola Profil" — item menu dropdown akun. Ganti foto, nama (dipecah jadi
/// depan/belakang di form ini saja; backend & layar lain tetap satu field
/// `nama` gabungan supaya tidak perlu migrasi skema tambahan), email, nomor
/// HP, dan bio.
class KelolaProfilScreen extends StatefulWidget {
  const KelolaProfilScreen({
    super.key,
    this.appBar = const MuridAppBar(),
    this.bottomNavigationBar = const AppBottomNav(currentIndex: 3),
  });

  /// Guru memakai [GuruAppBar] + tanpa bottom nav lewat parameter ini,
  /// supaya screen ini tidak perlu diduplikasi untuk dua role.
  final PreferredSizeWidget appBar;
  final Widget? bottomNavigationBar;

  @override
  State<KelolaProfilScreen> createState() => _KelolaProfilScreenState();
}

class _KelolaProfilScreenState extends State<KelolaProfilScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _depanController;
  late TextEditingController _belakangController;
  late TextEditingController _emailController;
  late TextEditingController _noHpController;
  late TextEditingController _bioController;

  bool _uploadingFoto = false;
  bool _saving = false;
  String? _error;
  bool _initialized = false;

  void _initFromUser(AppUser user) {
    if (_initialized) return;
    _initialized = true;
    final parts = user.nama.trim().split(RegExp(r'\s+'));
    _depanController = TextEditingController(text: parts.isNotEmpty ? parts.first : '');
    _belakangController = TextEditingController(text: parts.length > 1 ? parts.sublist(1).join(' ') : '');
    _emailController = TextEditingController(text: user.email);
    _noHpController = TextEditingController(text: user.noHp ?? '');
    _bioController = TextEditingController(text: user.bio ?? '');
  }

  @override
  void dispose() {
    if (_initialized) {
      _depanController.dispose();
      _belakangController.dispose();
      _emailController.dispose();
      _noHpController.dispose();
      _bioController.dispose();
    }
    super.dispose();
  }

  Future<void> _gantiFoto() async {
    final picker = ImagePicker();
    XFile? picked;
    try {
      picked = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1000, imageQuality: 85);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak bisa membuka galeri.')));
      }
      return;
    }
    if (picked == null) return;

    final size = await File(picked.path).length();
    if (size > _maxAvatarBytes) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ukuran foto maksimal 2MB. Pilih foto lain atau kompres dulu.')),
        );
      }
      return;
    }

    setState(() => _uploadingFoto = true);
    try {
      final formData = FormData.fromMap({
        'avatar': await MultipartFile.fromFile(picked.path, filename: picked.name),
      });
      final res = await ApiClient.instance.dio.post('/profile/avatar', data: formData);
      final updated = AppUser.fromJson(res.data['data']);
      if (mounted) {
        context.read<AuthController>().setUser(updated);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Foto profil berhasil diperbarui.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengunggah foto profil.')));
      }
    } finally {
      if (mounted) setState(() => _uploadingFoto = false);
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final nama = [_depanController.text.trim(), _belakangController.text.trim()]
        .where((s) => s.isNotEmpty)
        .join(' ');
    try {
      final res = await ApiClient.instance.dio.put('/profile', data: {
        'nama': nama,
        'email': _emailController.text.trim(),
        'no_hp': _noHpController.text.trim(),
        'bio': _bioController.text.trim(),
      });
      final updated = AppUser.fromJson(res.data['data']);
      if (mounted) {
        context.read<AuthController>().setUser(updated);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil disimpan.')));
      }
    } on DioException catch (e) {
      setState(() => _error = e.response?.data?['message'] ?? 'Gagal menyimpan profil.');
    } catch (_) {
      setState(() => _error = 'Gagal menyimpan profil.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    _initFromUser(user);

    return Scaffold(
      appBar: widget.appBar,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PageHeading('Kelola Profil'),
          Center(
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: const Color(0xFF731B24),
                  backgroundImage: user.avatarUrl != null ? CachedNetworkImageProvider(user.avatarUrl!) : null,
                  child: user.avatarUrl == null
                      ? Text(
                          user.nama.isNotEmpty ? user.nama[0].toUpperCase() : '?',
                          style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                        )
                      : null,
                ),
                if (_uploadingFoto)
                  const Positioned.fill(
                    child: CircleAvatar(
                      radius: 48,
                      backgroundColor: Colors.black38,
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: GestureDetector(
                    onTap: _uploadingFoto ? null : _gantiFoto,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(color: Color(0xFF731B24), shape: BoxShape.circle),
                      child: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('Maks. 2MB (JPG/PNG)', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
            ),
          ),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _depanController,
                        decoration: const InputDecoration(labelText: 'Nama Depan', border: OutlineInputBorder()),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _belakangController,
                        decoration: const InputDecoration(labelText: 'Nama Belakang', border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                  validator: (v) => (v == null || !v.contains('@')) ? 'Email tidak valid' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _noHpController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Nomor HP', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _bioController,
                  maxLines: 3,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    labelText: 'Bio',
                    border: OutlineInputBorder(),
                    hintText: 'Ceritakan sedikit tentang dirimu...',
                    alignLabelWithHint: true,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 4),
                  Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 12)),
                ],
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _simpan,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF731B24),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Simpan Perubahan'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: widget.bottomNavigationBar,
    );
  }
}
