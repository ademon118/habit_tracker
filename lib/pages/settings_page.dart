import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:image_picker/image_picker.dart';
import '../services/profile_service.dart';

/// On macOS, image_picker only supports gallery (file picker); camera is not supported.
bool get _isMacOS => Platform.isMacOS;

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _displayName = ProfileService.defaultName;
  String? _profileImagePath;
  int _profileImageVersion = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final name = await ProfileService.getDisplayName();
    final path = await ProfileService.getProfileImagePath();
    if (!mounted) return;
    setState(() {
      _displayName = name;
      _profileImagePath = path;
    });
  }

  /// Use a new ImagePicker per call so camera and gallery work every time on iOS.
  /// On macOS only gallery (file picker) is supported; camera opens gallery too.
  Future<void> _pickImage(ImageSource source) async {
    final effectiveSource = _isMacOS ? ImageSource.gallery : source;
    final XFile? file = await ImagePicker().pickImage(
      source: effectiveSource,
      maxWidth: _isMacOS ? null : 512,
      maxHeight: _isMacOS ? null : 512,
      imageQuality: _isMacOS ? 100 : 85,
    );
    if (file == null || !mounted) return;
    final saved = await ProfileService.saveProfileImage(file.path);
    if (saved != null && mounted) {
      await FileImage(File(saved)).evict();
      if (!mounted) return;
      setState(() {
        _profileImagePath = saved;
        _profileImageVersion++;
      });
    }
  }

  void _showImageSourceBottomSheet() {
    // On macOS, image_picker has no camera support—only file picker. Show a single option.
    if (_isMacOS) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (!mounted) return;
        _pickImage(ImageSource.gallery);
      });
      return;
    }
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext modalContext) => CupertinoActionSheet(
        title: Text(
          'Select Image',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: CupertinoColors.systemGrey,
          ),
        ),
        actions: <CupertinoActionSheetAction>[
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(modalContext);
              // Run picker after sheet is fully dismissed so iOS camera/gallery opens reliably.
              Future.delayed(const Duration(milliseconds: 350), () {
                if (!mounted) return;
                _pickImage(ImageSource.camera);
              });
            },
            child: const Text('Camera'),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(modalContext);
              Future.delayed(const Duration(milliseconds: 350), () {
                if (!mounted) return;
                _pickImage(ImageSource.gallery);
              });
            },
            child: const Text('Photo Library'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(modalContext),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  Future<void> _editName() async {
    final controller = TextEditingController(text: _displayName);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Your name',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == null || !mounted) return;
    final name = result.trim().isEmpty ? ProfileService.defaultName : result.trim();
    await ProfileService.setDisplayName(name);
    if (mounted) setState(() => _displayName = name);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Settings',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          children: [
            // Profile section (like reference image)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _showImageSourceBottomSheet,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircleAvatar(
                          key: ValueKey('profile_$_profileImageVersion'),
                          radius: 36,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: _profileImagePath != null
                              ? FileImage(File(_profileImagePath!))
                              : null,
                          child: _profileImagePath == null
                              ? Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Colors.grey.shade500,
                                )
                              : null,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF43A047),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                _displayName,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: _editName,
                              child: Icon(
                                Icons.edit,
                                size: 20,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap photo to change • Tap pencil to edit name',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            _SettingsSection(
              title: 'Account',
              children: [
                _SettingsTile(icon: Icons.notifications_outlined, title: 'Notifications'),
              ],
            ),
            _SettingsSection(
              title: 'Preferences',
              children: [
                _SettingsTile(icon: Icons.palette_outlined, title: 'Appearance'),
                _SettingsTile(icon: Icons.language, title: 'Language'),
              ],
            ),
            _SettingsSection(
              title: 'Security',
              children: [
                _SettingsTile(
                  icon: Icons.face_retouching_natural,
                  title: 'Face ID',
                  subtitle: 'Required to open Settings',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, left: 20, right: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: Icon(icon, size: 22, color: Colors.grey.shade700),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            )
          : null,
      trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400, size: 22),
      onTap: () {},
    );
  }
}
