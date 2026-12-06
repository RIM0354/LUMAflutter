import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../providers/session_provider.dart';
import '../services/user_service.dart';
import '../theme/app_theme.dart';
import '../widgets/page_route_3d.dart';
import 'add_clothing_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _userService = UserService();
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _birthdayController = TextEditingController();
  final _addressController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _cityController = TextEditingController();

  AppUser? _user;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    _birthdayController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final sessionUser = context.read<SessionProvider>().user;
    AppUser? user = sessionUser;
    if (sessionUser != null) {
      try {
        user = await _userService.getUser(sessionUser.id) ?? sessionUser;
      } catch (e) {
        debugPrint('Erreur de lecture du profil : $e');
      }
    }
    if (!mounted) return;
    setState(() {
      _user = user;
      _loading = false;
      _loginController.text = user?.login ?? '';
      _passwordController.text = user?.password ?? '';
      _birthdayController.text = user?.birthday ?? '';
      _addressController.text = user?.address ?? '';
      _postalCodeController.text = user?.postalCode ?? '';
      _cityController.text = user?.city ?? '';
    });
  }

  Future<void> _onSave() async {
    final user = _user;
    if (user == null) return;
    final updated = AppUser(
      id: user.id,
      login: user.login,
      password: _passwordController.text,
      birthday: _birthdayController.text,
      address: _addressController.text,
      postalCode: _postalCodeController.text,
      city: _cityController.text,
    );
    final session = context.read<SessionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await _userService.updateUser(updated);
      session.updateUser(updated);
      _user = updated;
      messenger.showSnackBar(
        const SnackBar(content: Text('Profil enregistré')),
      );
    } catch (e) {
      debugPrint('Erreur de sauvegarde du profil : $e');
      messenger.showSnackBar(
        const SnackBar(content: Text("Impossible d'enregistrer le profil")),
      );
    }
    if (mounted) setState(() => _saving = false);
  }

  void _onLogout() {
    context.read<SessionProvider>().signOut();
    Navigator.of(context).pushAndRemoveUntil(
      PageRoute3D(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _pickBirthday() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    _birthdayController.text =
        '${twoDigits(picked.day)}/${twoDigits(picked.month)}/${picked.year}';
  }

  @override
  Widget build(BuildContext context) {
    final login = TextField(
      controller: _loginController,
      readOnly: true,
      decoration: const InputDecoration(
        isDense: true,
        labelText: 'Login',
        prefixIcon: Icon(Icons.person),
      ),
    );
    final password = TextField(
      controller: _passwordController,
      obscureText: true,
      decoration: const InputDecoration(
        isDense: true,
        labelText: 'Password',
        prefixIcon: Icon(Icons.lock),
      ),
    );
    final birthday = TextField(
      controller: _birthdayController,
      decoration: InputDecoration(
        isDense: true,
        labelText: 'Anniversaire',
        prefixIcon: const Icon(Icons.cake),
        suffixIcon: IconButton(
          icon: const Icon(Icons.calendar_month),
          onPressed: _pickBirthday,
        ),
      ),
    );
    final postalCode = TextField(
      controller: _postalCodeController,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(
        isDense: true,
        labelText: 'Code postal',
        prefixIcon: Icon(Icons.markunread_mailbox),
      ),
    );
    final address = TextField(
      controller: _addressController,
      decoration: const InputDecoration(
        isDense: true,
        labelText: 'Adresse',
        prefixIcon: Icon(Icons.home),
      ),
    );
    final city = TextField(
      controller: _cityController,
      decoration: const InputDecoration(
        isDense: true,
        labelText: 'Ville',
        prefixIcon: Icon(Icons.location_city),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('MON PROFIL')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 600;
                      Widget pair(Widget a, Widget b) => wide
                          ? Row(
                              children: [
                                Expanded(child: a),
                                const SizedBox(width: 16),
                                Expanded(child: b),
                              ],
                            )
                          : Column(
                              children: [a, const SizedBox(height: 10), b],
                            );

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          pair(login, password),
                          const SizedBox(height: 10),
                          pair(birthday, postalCode),
                          const SizedBox(height: 10),
                          pair(address, city),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: _saving ? null : _onSave,
                            child: const Text('Valider'),
                          ),
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              PageRoute3D(
                                builder: (_) => const AddClothingScreen(),
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppTheme.accent,
                              side: const BorderSide(color: AppTheme.accent),
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('Ajouter un vêtement'),
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: _onLogout,
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.danger,
                            ),
                            child: const Text('Se déconnecter'),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }
}
