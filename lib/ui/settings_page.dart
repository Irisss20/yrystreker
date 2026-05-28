import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import '../components/my_gradient.dart';
import '../models/model_transaction.dart';
import '../cubits/app_session_cubit.dart';
import '../river_states/local_sum_provider.dart';
import '../river_states/currencyProvider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final Box _settingsBox;
  late String _username;
  late String _currency;
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    _settingsBox = Hive.box('settings');
    _username = _settingsBox.get('username', defaultValue: 'Пользователь');
    _currency = _settingsBox.get('preferred_currency', defaultValue: 'KGS');
    _notificationsEnabled = _settingsBox.get('notifications', defaultValue: true);
  }

  void _saveUsername(String name) {
    setState(() {
      _username = name;
    });
    _settingsBox.put('username', name);
  }

  void _saveCurrency(String currency) {
    setState(() {
      _currency = currency;
    });
    _settingsBox.put('preferred_currency', currency);
  }

  void _toggleNotifications(bool value) {
    setState(() {
      _notificationsEnabled = value;
    });
    _settingsBox.put('notifications', value);
  }

  void _showEditNameDialog() {
    final controller = TextEditingController(text: _username);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 32,
          top: 32,
          left: 24,
          right: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Изменить имя",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2E1A1C), letterSpacing: -0.5),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: controller,
              autofocus: true,
              style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2E1A1C)),
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF5EFEF),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                hintText: "Введите ваше имя",
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  if (controller.text.trim().isNotEmpty) _saveUsername(controller.text.trim());
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE11D48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text("Сохранить", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePinDialog() async {
    final currentPinController = TextEditingController();
    final newPinController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    const storage = FlutterSecureStorage();
    final savedPin = await storage.read(key: 'user_pin');

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 32,
          top: 32,
          left: 24,
          right: 24,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Изменение PIN-кода",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2E1A1C), letterSpacing: -0.5),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: currentPinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2E1A1C)),
                decoration: InputDecoration(
                  labelText: 'Текущий PIN',
                  filled: true,
                  fillColor: const Color(0xFFF5EFEF),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
                validator: (value) {
                  if (value != savedPin) {
                    return 'Неверный текущий PIN';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: newPinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2E1A1C)),
                decoration: InputDecoration(
                  labelText: 'Новый PIN (4 цифры)',
                  filled: true,
                  fillColor: const Color(0xFFF5EFEF),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
                validator: (value) {
                  if (value == null || value.length < 4) {
                    return 'PIN должен состоять из 4 цифр';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      context.read<AppSessionCubit>().setPin(newPinController.text);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('PIN-код успешно изменен!'),
                          backgroundColor: const Color(0xFFE11D48),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE11D48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text("Сохранить изменения", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClearHistoryDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Сброс данных",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2E1A1C), letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            Text(
              "Вы уверены, что хотите удалить ВСЮ историю транзакций? Это действие необратимо.",
              style: TextStyle(fontSize: 15, color: const Color(0xFF2E1A1C).withOpacity(0.6), fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: const Text("Отмена", style: TextStyle(color: Color(0xFF2E1A1C), fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () async {
                        final historyBox = Hive.box<ModelTransaction>('history');
                        await historyBox.clear();
                        if (mounted) {
                          context.read<LocalSumProvider>().refresh();
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Вся история очищена!'),
                              backgroundColor: const Color(0xFFE11D48),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE11D48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text("Удалить всё", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Выход из аккаунта",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2E1A1C), letterSpacing: -0.5),
            ),
            const SizedBox(height: 12),
            Text(
              "Вы уверены, что хотите выйти? Все ваши данные и настройки (включая PIN-код) будут полностью удалены. Использовать приложение без аккаунта невозможно.",
              style: TextStyle(fontSize: 15, color: const Color(0xFF2E1A1C).withOpacity(0.6), fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: const Text("Отмена", style: TextStyle(color: Color(0xFF2E1A1C), fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        context.read<AppSessionCubit>().logout();
                        context.read<LocalSumProvider>().refresh();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE11D48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text("Выйти", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCurrencyPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Выберите валюту",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF2E1A1C), letterSpacing: -0.5),
            ),
            const SizedBox(height: 24),
            ...['KGS', 'USD', 'EUR', 'RUB'].map((currency) => ListTile(
              title: Text(currency, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF2E1A1C))),
              trailing: _currency == currency ? const Icon(Icons.check_circle_rounded, color: Color(0xFFE11D48)) : null,
              onTap: () {
                _saveCurrency(currency);
                Navigator.pop(context);
              },
            )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyProvider = context.watch<CurrencyProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F9),
      appBar: AppBar(
        title: const Text("Настройки"),
        actions: [
          IconButton(
            onPressed: () => _showLogoutDialog(),
            icon: const Icon(Icons.logout_rounded, color: Color(0xFFE11D48)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(height: 20),
            _buildProfileCard(),
            const SizedBox(height: 32),
            _buildSectionTitle("ОСНОВНОЕ"),
            _buildSettingsGroup([
              _buildSettingTile(
                icon: Icons.currency_exchange_rounded,
                title: "Валюта",
                trailing: Text(
                  _currency,
                  style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFFE11D48)),
                ),
                onTap: _showCurrencyPicker,
              ),
              _buildSettingTile(
                icon: Icons.notifications_active_outlined,
                title: "Уведомления",
                trailing: Switch.adaptive(
                  value: _notificationsEnabled,
                  activeColor: const Color(0xFFE11D48),
                  onChanged: _toggleNotifications,
                ),
              ),
            ]),
            const SizedBox(height: 32),
            _buildSectionTitle("БЕЗОПАСНОСТЬ"),
            _buildSettingsGroup([
              _buildSettingTile(
                icon: Icons.lock_person_outlined,
                title: "Изменить PIN-код",
                onTap: _showChangePinDialog,
              ),
              _buildSettingTile(
                icon: Icons.refresh_rounded,
                title: "Обновить курс валют",
                subtitle: currencyProvider.isLoading
                    ? 'Загрузка...'
                    : 'USD: ${currencyProvider.usdCourse.toStringAsFixed(2)} KGS',
                trailing: currencyProvider.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFFE11D48)),
                      )
                    : null,
                onTap: () {
                  context.read<CurrencyProvider>().fetchCurrency();
                },
              ),
            ]),
            const SizedBox(height: 32),
            _buildSectionTitle("ПРИЛОЖЕНИЕ"),
            _buildSettingsGroup([
              _buildSettingTile(
                icon: Icons.info_outline_rounded,
                title: "О программе",
                subtitle: "yBank Ruby v1.0.0",
                onTap: () {},
              ),
              _buildSettingTile(
                icon: Icons.delete_outline_rounded,
                title: "Очистить все данные",
                titleColor: const Color(0xFFE11D48),
                onTap: _showClearHistoryDialog,
              ),
            ]),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: myGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE11D48).withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person_rounded, color: Colors.white, size: 32),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _username,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: -0.3),
                ),
                Text(
                  "Личный профиль",
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _showEditNameDialog,
            icon: const Icon(Icons.edit_note_rounded, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 8, bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: const Color(0xFF2E1A1C).withOpacity(0.4),
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF1F1F1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.015),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? titleColor,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFBF8F8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFFE11D48), size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: titleColor ?? const Color(0xFF2E1A1C),
        ),
      ),
      subtitle: subtitle != null ? Text(subtitle, style: TextStyle(color: const Color(0xFF2E1A1C).withOpacity(0.5), fontSize: 13, fontWeight: FontWeight.w600)) : null,
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded, color: Colors.black12),
    );
  }
}
