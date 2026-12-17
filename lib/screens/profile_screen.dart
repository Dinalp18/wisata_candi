import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi/data/user_session.dart';
import 'package:wisata_candi/widget/edit_fullname_dialog.dart';
import 'package:wisata_candi/widget/profile_info_item.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const String _profileImageKey = 'profile_image_path';

  final ImagePicker _picker = ImagePicker();
  String _imageFile = '';

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPath = prefs.getString(_profileImageKey) ?? '';
    if (savedPath.isNotEmpty && mounted) {
      setState(() {
        _imageFile = savedPath;
      });
    }
  }

  Future<void> _saveProfileImage(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileImageKey, path);
  }

  Future<void> _getImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        await _saveProfileImage(pickedFile.path);
        if (!mounted) return;
        setState(() {
          _imageFile = pickedFile.path;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengambil gambar: $e')),
      );
    }
  }

  void _showPicker() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Pilih Sumber Gambar',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Galeri'),
                onTap: () {
                  Navigator.pop(context);
                  _getImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Kamera'),
                onTap: () {
                  Navigator.pop(context);
                  _getImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  ImageProvider _buildProfileImageProvider() {
    if (_imageFile.isNotEmpty) {
      if (kIsWeb) {
        return NetworkImage(_imageFile);
      }
      final file = File(_imageFile);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }
    return const AssetImage('images/borobudur.jpg');
  }

  Future<void> _editFullName(String currentName) async {
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => EditFullNameDialog(currentFullName: currentName),
    );
    if (newName != null && newName.isNotEmpty) {
      UserSession.instance.updateFullName(newName);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama lengkap berhasil diperbarui')),
      );
    }
  }

  void _signIn() {
    Navigator.pushNamed(context, '/signin');
  }

  void _signOut() {
    UserSession.instance.signOut();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Berhasil keluar dari akun')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
      ),
      body: ListenableBuilder(
        listenable: UserSession.instance,
        builder: (context, _) {
          final session = UserSession.instance;
          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: 200,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        height: 150,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Colors.deepPurple,
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'images/prambanan.jpg',
                              fit: BoxFit.cover,
                            ),
                            Container(
                              color: Colors.deepPurple.withValues(alpha: 0.55),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 4),
                              ),
                              child: CircleAvatar(
                                radius: 50,
                                backgroundColor: Colors.deepPurple.shade100,
                                backgroundImage: _buildProfileImageProvider(),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.deepPurple,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2),
                              ),
                              child: IconButton(
                                onPressed: _showPicker,
                                icon: Icon(
                                  Icons.camera_alt,
                                  color: Colors.deepPurple[50],
                                  size: 20,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 36,
                                  minHeight: 36,
                                ),
                                padding: EdgeInsets.zero,
                                tooltip: 'Ubah foto profil',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Divider(color: Colors.deepPurple.shade100),
                      const SizedBox(height: 8),
                      ProfileInfoItem(
                        icon: Icons.lock,
                        label: 'Pengguna',
                        value: session.username,
                        iconColor: Colors.amber,
                      ),
                      const SizedBox(height: 8),
                      Divider(color: Colors.deepPurple.shade100),
                      const SizedBox(height: 8),
                      ProfileInfoItem(
                        icon: Icons.person,
                        label: 'Nama',
                        value: session.fullName,
                        iconColor: Colors.blue,
                        showEditIcon: session.isSignedIn,
                        onEditPressed: () => _editFullName(session.fullName),
                      ),
                      const SizedBox(height: 8),
                      Divider(color: Colors.deepPurple.shade100),
                      const SizedBox(height: 8),
                      ProfileInfoItem(
                        icon: Icons.favorite,
                        label: 'Favorit',
                        value: '${session.favoriteCount}',
                        iconColor: Colors.red,
                      ),
                      const SizedBox(height: 8),
                      Divider(color: Colors.deepPurple.shade100),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: session.isSignedIn ? _signOut : _signIn,
                          icon: Icon(
                            session.isSignedIn ? Icons.logout : Icons.login,
                          ),
                          label: Text(
                            session.isSignedIn ? 'Sign Out' : 'Sign In',
                          ),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
