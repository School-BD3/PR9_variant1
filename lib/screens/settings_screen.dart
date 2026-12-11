import 'package:flutter/material.dart';
import '../models/user_preferences.dart';
import '../services/preferences_manager.dart';

class SettingsScreen extends StatefulWidget {
  final void Function(String theme, double fontSize) onAppearanceChanged;
  const SettingsScreen({super.key, required this.onAppearanceChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _manager = PreferencesManager.instance;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _ageController = TextEditingController();
  final _categoryController = TextEditingController();
  late UserPreferences _prefs;
  bool _saving = false;

  bool get _english => _prefs.language == 'English';
  String t(String uk, String en) => _english ? en : uk;

  @override
  void initState() {
    super.initState();
    _prefs = _manager.current;
    _nameController.text = _prefs.name;
    _emailController.text = _prefs.email;
    _ageController.text = _prefs.age.toString();
  }

  @override
  void dispose() {
    _nameController.dispose(); _emailController.dispose();
    _ageController.dispose(); _categoryController.dispose();
    super.dispose();
  }

  Future<void> _update(UserPreferences next, {bool showMessage = true}) async {
    setState(() { _prefs = next; _saving = true; });
    widget.onAppearanceChanged(next.themeMode, next.fontSize);
    try {
      await _manager.updatePreferences(next);
      if (!mounted) return;
      if (showMessage) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(t('Налаштування збережено', 'Settings saved')),
          duration: const Duration(milliseconds: 900),
        ));
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _section(String title, IconData icon, List<Widget> children) => Card(
    child: Padding(
      padding: EdgeInsets.all(_prefs.compactMode ? 10 : 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(icon, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 10),
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold))]),
        const SizedBox(height: 14), ...children,
      ]),
    ),
  );

  Widget _field(String label, TextEditingController controller, {TextInputType? type, String? hint}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(controller: controller, keyboardType: type, decoration: InputDecoration(labelText: label, hintText: hint),
      onChanged: (_) => _saveProfile()),
  );

  void _saveProfile() {
    final age = int.tryParse(_ageController.text);
    _update(_prefs.copyWith(name: _nameController.text, email: _emailController.text,
      age: age != null && age >= 0 && age <= 120 ? age : _prefs.age), showMessage: false);
  }

  Future<void> _addCategory() async {
    final value = _categoryController.text.trim();
    if (value.isEmpty || _prefs.favoriteCategories.contains(value)) return;
    _categoryController.clear();
    await _update(_prefs.copyWith(favoriteCategories: [..._prefs.favoriteCategories, value]));
  }

  Future<void> _reset() async {
    final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: Text(t('Скинути налаштування?', 'Reset settings?')),
      content: Text(t('Усі поточні значення буде замінено типовими.', 'All current values will be replaced with defaults.')),
      actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t('Скасувати', 'Cancel'))),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t('Скинути', 'Reset')))],
    ));
    if (confirmed != true) return;
    try {
      await _manager.resetPreferences();
      final next = _manager.current;
      _nameController.text = next.name; _emailController.text = next.email; _ageController.text = next.age.toString();
      await _update(next);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$error')));
    }
  }

  void _export() {
    showDialog<void>(context: context, builder: (context) => AlertDialog(
      title: Text(t('Експорт налаштувань (JSON)', 'Export settings (JSON)')),
      content: SizedBox(width: 520, child: SingleChildScrollView(child: SelectableText(_manager.exportAsJson(), style: const TextStyle(fontFamily: 'monospace')))),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(t('Закрити', 'Close')))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final gap = SizedBox(height: _prefs.compactMode ? 4 : 8);
    return Scaffold(
      appBar: AppBar(title: Text(t('Менеджер налаштувань', 'Preferences manager')),
        actions: [if (_saving) const Padding(padding: EdgeInsets.all(16), child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))) ]),
      body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: ListView(padding: const EdgeInsets.all(16), children: [
        _section(t('Профіль користувача', 'User profile'), Icons.person_outline, [
          _field(t('Ім’я', 'Name'), _nameController),
          _field('Email', _emailController, type: TextInputType.emailAddress),
          Row(children: [Expanded(child: _field(t('Вік', 'Age'), _ageController, type: TextInputType.number)), const SizedBox(width: 12),
            Expanded(child: InputDecorator(decoration: InputDecoration(labelText: t('Дата реєстрації', 'Registration date')),
              child: Text(_prefs.registrationDate.isEmpty ? '—' : _prefs.registrationDate))) ]),
        ]),
        _section(t('Вигляд', 'Appearance'), Icons.palette_outlined, [
          Text(t('Тема', 'Theme'), style: const TextStyle(fontWeight: FontWeight.w600)), gap,
          SizedBox(width: double.infinity, child: SegmentedButton<String>(segments: [
            ButtonSegment(value: 'light', label: Text(t('Світла', 'Light')), icon: const Icon(Icons.light_mode_outlined)),
            ButtonSegment(value: 'dark', label: Text(t('Темна', 'Dark')), icon: const Icon(Icons.dark_mode_outlined)),
            ButtonSegment(value: 'system', label: Text(t('Системна', 'System')), icon: const Icon(Icons.settings_suggest_outlined)),
          ], selected: {_prefs.themeMode}, onSelectionChanged: (v) => _update(_prefs.copyWith(themeMode: v.first)))),
          const SizedBox(height: 16),
          Row(children: [Text(t('Розмір шрифту', 'Font size')), const Spacer(), Text(_prefs.fontSize.round().toString())]),
          Slider(value: _prefs.fontSize.clamp(12, 24), min: 12, max: 24, divisions: 12, label: _prefs.fontSize.round().toString(),
            onChanged: (v) => _update(_prefs.copyWith(fontSize: v), showMessage: false)),
          DropdownButtonFormField<String>(initialValue: _prefs.language, decoration: InputDecoration(labelText: t('Мова', 'Language')),
            items: const [DropdownMenuItem(value: 'Українська', child: Text('Українська')), DropdownMenuItem(value: 'English', child: Text('English'))],
            onChanged: (v) { if (v != null) _update(_prefs.copyWith(language: v)); }),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(t('Компактний режим', 'Compact mode')),
            value: _prefs.compactMode, onChanged: (v) => _update(_prefs.copyWith(compactMode: v))),
        ]),
        _section(t('Сповіщення', 'Notifications'), Icons.notifications_outlined, [
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Push'), value: _prefs.pushNotifications,
            onChanged: (v) => _update(_prefs.copyWith(pushNotifications: v))),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Email'), value: _prefs.emailNotifications,
            onChanged: (v) => _update(_prefs.copyWith(emailNotifications: v))),
          SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(t('Звуки', 'Sounds')), value: _prefs.soundNotifications,
            onChanged: (v) => _update(_prefs.copyWith(soundNotifications: v))),
          DropdownButtonFormField<int>(initialValue: _prefs.reminderFrequency, decoration: InputDecoration(labelText: t('Частота нагадувань', 'Reminder frequency')),
            items: [1, 2, 3, 7, 14].map((v) => DropdownMenuItem(value: v, child: Text(t('Кожні $v дн.', 'Every $v day(s)')))).toList(),
            onChanged: (v) { if (v != null) _update(_prefs.copyWith(reminderFrequency: v)); }),
        ]),
        _section(t('Улюблені категорії', 'Favorite categories'), Icons.category_outlined, [
          Row(children: [Expanded(child: TextField(controller: _categoryController, decoration: InputDecoration(labelText: t('Нова категорія', 'New category')),
            onSubmitted: (_) => _addCategory())), const SizedBox(width: 8), IconButton.filled(onPressed: _addCategory, icon: const Icon(Icons.add), tooltip: t('Додати', 'Add'))]),
          const SizedBox(height: 10),
          if (_prefs.favoriteCategories.isEmpty) Text(t('Категорії ще не додані', 'No categories added yet'), style: Theme.of(context).textTheme.bodySmall),
          Wrap(spacing: 8, runSpacing: 4, children: _prefs.favoriteCategories.map((category) => InputChip(label: Text(category),
            onDeleted: () => _update(_prefs.copyWith(favoriteCategories: _prefs.favoriteCategories.where((c) => c != category).toList())))).toList()),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 12, runSpacing: 8, children: [
          OutlinedButton.icon(onPressed: _reset, icon: const Icon(Icons.restart_alt), label: Text(t('Скинути до типових', 'Reset to defaults'))),
          FilledButton.icon(onPressed: _export, icon: const Icon(Icons.data_object), label: Text(t('Експортувати JSON', 'Export JSON'))),
        ]),
        const SizedBox(height: 24),
        Center(child: Text(t('Дані зберігаються локально на пристрої', 'Data is stored locally on this device'), style: Theme.of(context).textTheme.bodySmall)),
      ]))),
    );
  }
}
