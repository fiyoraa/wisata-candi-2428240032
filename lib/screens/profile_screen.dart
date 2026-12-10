import 'dart:io';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proyek_candiii/data/candi_data.dart';
import 'package:proyek_candiii/widgets/profile_info_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSignedIn = false;
  String fullName = '';
  String userName = '';
  int favoriteCandiCount = 0;
  String _profileImagePath = '';
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('profile_image_path') ?? '';
    if (!mounted) return;
    setState(() {
      _profileImagePath = path;
    });
  }

  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', pickedFile.path);
      if (!mounted) return;
      setState(() {
        _profileImagePath = pickedFile.path;
      });
    }
  }

  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(title: Text('Image Source')),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final signedIn = prefs.getBool('isSignedIn') ?? false;

    if (!signedIn) {
      if (!mounted) return;
      setState(() {
        isSignedIn = false;
        fullName = '';
        userName = '';
        favoriteCandiCount = 0;
      });
      return;
    }

    String decryptedFullName = '';
    String decryptedUserName = '';

    final encryptedFullName = prefs.getString('fullname') ?? '';
    final encryptedUserName = prefs.getString('username') ?? '';
    final keyString = prefs.getString('key') ?? '';
    final ivString = prefs.getString('iv') ?? '';

    if (keyString.isNotEmpty && ivString.isNotEmpty) {
      try {
        final key = encrypt.Key.fromBase64(keyString);
        final iv = encrypt.IV.fromBase64(ivString);
        final encrypter = encrypt.Encrypter(encrypt.AES(key));

        if (encryptedFullName.isNotEmpty) {
          decryptedFullName = encrypter.decrypt64(encryptedFullName, iv: iv);
        }
        if (encryptedUserName.isNotEmpty) {
          decryptedUserName = encrypter.decrypt64(encryptedUserName, iv: iv);
        }
      } catch (_) {
        decryptedFullName = '';
        decryptedUserName = '';
      }
    }

    final favCount = candiList
        .where((candi) => prefs.getBool('favorite_${candi.name}') ?? false)
        .length;

    if (!mounted) return;
    setState(() {
      isSignedIn = true;
      fullName = decryptedFullName;
      userName = decryptedUserName;
      favoriteCandiCount = favCount;
    });
  }

  Future<void> signIn() async {
    await Navigator.pushNamed(context, '/signin');
    if (mounted) {
      await _loadUserData();
    }
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    await prefs.setString('fullname', '');
    await prefs.setString('username', '');
    await prefs.setString('password', '');
    await prefs.remove('profile_image_path');
    if (!mounted) return;
    setState(() {
      isSignedIn = false;
      fullName = '';
      userName = '';
      favoriteCandiCount = 0;
      _profileImagePath = '';
    });
  }

  Future<void> _editFullName() async {
    final controller = TextEditingController(text: fullName);
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ubah Nama Lengkap'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Nama Lengkap',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newName == null || newName.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final keyString = prefs.getString('key') ?? '';
    final ivString = prefs.getString('iv') ?? '';
    if (keyString.isNotEmpty && ivString.isNotEmpty) {
      final key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(ivString);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));
      final encryptedFullName = encrypter.encrypt(newName, iv: iv);
      await prefs.setString('fullname', encryptedFullName.base64);
    }

    if (!mounted) return;
    setState(() {
      fullName = newName;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
          children: [
            Container(
              height: 200,
              width: double.infinity,
              color: Colors.deepPurple,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 150),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.deepPurple,
                                width: 2,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: CircleAvatar(
                              radius: 50,
                              backgroundImage: _profileImagePath.isNotEmpty
                                  ? FileImage(File(_profileImagePath))
                                  : const AssetImage(
                                      'images/placeholder_image.png',
                                    ),
                            ),
                          ),
                          if (isSignedIn)
                            IconButton(
                              onPressed: _showPicker,
                              icon: Icon(
                                Icons.camera_alt,
                                color: Colors.deepPurple[50],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 4),
                  ProfileInfoItem(
                    icon: Icons.lock,
                    label: 'Pengguna',
                    value: userName,
                    iconColor: Colors.amber,
                  ),
                  const SizedBox(height: 4),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 4),
                  ProfileInfoItem(
                    icon: Icons.person,
                    label: 'Nama',
                    value: fullName,
                    showEditIcon: isSignedIn,
                    onEditPressed: _editFullName,
                    iconColor: Colors.blue,
                  ),
                  const SizedBox(height: 4),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 4),
                  ProfileInfoItem(
                    icon: Icons.favorite,
                    label: 'Favorit',
                    value: favoriteCandiCount > 0 ? '$favoriteCandiCount' : '',
                    iconColor: Colors.red,
                  ),
                  const SizedBox(height: 4),
                  Divider(color: Colors.deepPurple[100]),
                  const SizedBox(height: 20),
                  isSignedIn
                      ? TextButton(
                          onPressed: signOut,
                          child: const Text('Sign Out'),
                        )
                      : TextButton(
                          onPressed: signIn,
                          child: const Text('Sign In'),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
