import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../api_client.dart';
import '../models.dart';
import '../session_store.dart';
import '../widgets/neu.dart';
import '../widgets/appearance_switch.dart';

class ProfileScreen extends StatefulWidget {
  final AppUser me;
  const ProfileScreen({super.key, required this.me});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _api = ApiClient();
  late final TextEditingController _username;
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _birthDate; // ДД.ММ.РРРР
  String? _gender;
  late bool _profilePublic;
  late final TextEditingController _displayName;
  late String _savedLogin;
  bool _saving = false;
  String? _error;
  String? _success;
  String? _privacyNotice;
  Timer? _noticeTimer;
  bool _soundMuted = false;

  @override
  void initState() {
    super.initState();
    _username = TextEditingController(text: widget.me.username);
    _savedLogin = widget.me.username;
    _displayName = TextEditingController(text: widget.me.displayName);
    _firstName = TextEditingController(text: widget.me.firstName);
    _lastName = TextEditingController(text: widget.me.lastName);
    _birthDate = TextEditingController(text: _isoToDisplay(widget.me.birthDate));
    _gender = widget.me.gender.isEmpty ? null : widget.me.gender;
    _profilePublic = widget.me.profilePublic;
    _username.addListener(() {
      if (mounted) setState(() {});
    });
    SessionStore.getSoundMuted().then((muted) {
      if (mounted) setState(() => _soundMuted = muted);
    });
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    super.dispose();
  }

  String _isoToDisplay(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final parts = iso.split('-');
    if (parts.length != 3) return '';
    return '${parts[2]}.${parts[1]}.${parts[0]}';
  }

  String? _displayToIso(String display) {
    final trimmed = display.trim();
    if (trimmed.isEmpty) return null;
    final parts = trimmed.split('.');
    if (parts.length != 3) return null;
    final d = parts[0].padLeft(2, '0');
    final m = parts[1].padLeft(2, '0');
    final y = parts[2];
    return '$y-$m-$d';
  }

  void _showAvatarTip() {
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('ми ще робимо цю фічу'), duration: Duration(milliseconds: 2200)),
    );
  }

  Future<void> _copyLogin() async {
    final value = _username.text.trim();
    if (value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Скопійовано'), duration: Duration(milliseconds: 1800)),
    );
  }

  Future<bool> _save({bool? profilePublic, bool quiet = false}) async {
    setState(() {
      _saving = true;
      _error = null;
      if (!quiet) _success = null;
    });
    final nextPublic = profilePublic ?? _profilePublic;
    try {
      final updated = await _api.patchMe(
        username: _username.text.trim(),
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        birthDate: _displayToIso(_birthDate.text),
        gender: _gender,
        profilePublic: nextPublic,
        displayName: _displayName.text.trim(),
      );
      if (!mounted) return false;
      setState(() {
        _savedLogin = updated.username;
        _profilePublic = updated.profilePublic;
        if (!quiet) _success = 'Збережено';
      });
      return true;
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.userMessage);
      return false;
    } catch (_) {
      if (mounted) setState(() => _error = 'Не вдалося зберегти');
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _togglePrivacy() async {
    if (_privacyNotice != null || _saving) return;
    final nextPublic = !_profilePublic;
    setState(() {
      _profilePublic = nextPublic;
      _privacyNotice = nextPublic
          ? 'Тепер вас можуть знайти за логіном'
          : 'Тепер ваш профіль скритий від пошуку.';
    });
    _noticeTimer?.cancel();
    _noticeTimer = Timer(const Duration(seconds: 7), () {
      if (!mounted) return;
      setState(() => _privacyNotice = null);
    });
    final ok = await _save(profilePublic: nextPublic, quiet: true);
    if (!mounted || ok) return;
    _noticeTimer?.cancel();
    setState(() {
      _profilePublic = !nextPublic;
      _privacyNotice = null;
    });
  }

  Widget _genderChip(String value, String label) {
    final selected = _gender == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _gender = selected ? null : value),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: appLook.isNew
              ? choiceDecoration(selected, radius: 18)
              : selected
              ? neuBox(inset: true, d: 3, b: 6, radius: 18)
              : neuBox(d: 3, b: 6, radius: 18),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: appLook.isNew
                  ? choiceLabelColor(selected)
                  : selected
                  ? (value == 'female' ? const Color.fromRGBO(236, 42, 131, 0.7) : kAccentBlue)
                  : kTextMuted,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AppearanceScope.of(context);
    return Scaffold(
      backgroundColor: kScaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: kTextMain),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Text('Профіль',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: kTextMain)),
                ],
              ),
              const SizedBox(height: 16),
              Center(
                child: GestureDetector(
                  onTap: _showAvatarTip,
                  child: Avatar(
                    username: publicName(_displayName.text, widget.me.username),
                    size: 88,
                    raised: true,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('Логін', style: TextStyle(color: kTextMuted, fontSize: 12)),
              const SizedBox(height: 6),
              NeuTextField(
                controller: _username,
                hint: 'Логін',
                trailing: IconButton(
                  onPressed: _copyLogin,
                  icon: Icon(Icons.copy_outlined, color: kTextMuted, size: 20),
                  tooltip: 'Скопіювати логін',
                ),
              ),
              if (_username.text.trim().isNotEmpty && _username.text.trim() != _savedLogin) ...[
                const SizedBox(height: 6),
                Text(
                  'Це ваш логін для входу. Після збереження входити потрібно буде з новим логіном.',
                  style: TextStyle(color: kAccentPink, fontSize: 11.5, height: 1.35, fontWeight: FontWeight.w700),
                ),
              ],
              const SizedBox(height: 16),
              Text('Ім\'я, яким бачать Вас інші користувачі', style: TextStyle(color: kTextMuted, fontSize: 12)),
              const SizedBox(height: 6),
              NeuTextField(controller: _displayName, hint: 'Як вас бачать інші'),
              const SizedBox(height: 16),
              Text("Ім'я", style: TextStyle(color: kTextMuted, fontSize: 12)),
              const SizedBox(height: 6),
              NeuTextField(controller: _firstName, hint: "Ім'я"),
              const SizedBox(height: 16),
              Text('Прізвище', style: TextStyle(color: kTextMuted, fontSize: 12)),
              const SizedBox(height: 6),
              NeuTextField(controller: _lastName, hint: 'Прізвище'),
              const SizedBox(height: 16),
              Text('Дата народження', style: TextStyle(color: kTextMuted, fontSize: 12)),
              const SizedBox(height: 6),
              NeuTextField(controller: _birthDate, hint: 'ДД.ММ.РРРР', keyboardType: TextInputType.datetime),
              const SizedBox(height: 16),
              Text('Стать', style: TextStyle(color: kTextMuted, fontSize: 12)),
              const SizedBox(height: 6),
              Row(children: [_genderChip('male', 'Чол'), _genderChip('female', 'Жін')]),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _privacyNotice != null || _saving ? null : _togglePrivacy,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: neuBox(d: 3, b: 6, radius: 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: !_profilePublic
                            ? neuBox(inset: true, d: 2, b: 4, radius: 9)
                            : neuBox(d: 2, b: 4, radius: 9),
                        alignment: Alignment.center,
                        child: !_profilePublic
                            ? Icon(Icons.check, size: 16, color: kAccentBlue)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _privacyNotice ??
                              (_profilePublic ? 'Увімкнути приватний профіль' : 'Увімкнути публічний профіль'),
                          style: TextStyle(fontWeight: FontWeight.w800, color: kTextMain, fontSize: 13, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  final next = !_soundMuted;
                  setState(() => _soundMuted = next);
                  SessionStore.setSoundMuted(next);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: neuBox(d: 3, b: 6, radius: 18),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        decoration: _soundMuted
                            ? neuBox(inset: true, d: 2, b: 4, radius: 9)
                            : neuBox(d: 2, b: 4, radius: 9),
                        alignment: Alignment.center,
                        child: _soundMuted
                            ? Icon(Icons.check, size: 16, color: kAccentBlue)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Вимкнути звук',
                          style: TextStyle(fontWeight: FontWeight.w800, color: kTextMain, fontSize: 13, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(_error!, style: const TextStyle(color: kDangerRed), textAlign: TextAlign.center),
              ],
              if (_success != null) ...[
                const SizedBox(height: 14),
                Text(_success!, style: TextStyle(color: kAccentBlue), textAlign: TextAlign.center),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('Тема', style: TextStyle(fontWeight: FontWeight.w800, color: kTextMain, fontSize: 13)),
                  const Spacer(),
                  const AppearanceSwitch(),
                ],
              ),
              const SizedBox(height: 22),
              NeuButton(label: 'Зберегти', onTap: () => _save(), loading: _saving, filled: true),
            ],
          ),
        ),
      ),
    );
  }
}
