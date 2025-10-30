import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = false;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 18, minute: 0);
  // Mapa para os dias da semana (Segunda-feira = 1, Domingo = 7)
  final Map<int, bool> _selectedDays = {
    1: false, // Segunda
    2: false, // Terça
    3: false, // Quarta
    4: false, // Quinta
    5: false, // Sexta
    6: false, // Sábado
    7: false, // Domingo
  };

  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    // Pede permissão para notificações no iOS ao entrar na tela
    _notificationService.requestIOSPermissions();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? false;
      final hour = prefs.getInt('notificationHour') ?? 18;
      final minute = prefs.getInt('notificationMinute') ?? 0;
      _selectedTime = TimeOfDay(hour: hour, minute: minute);
      for (var day in _selectedDays.keys) {
        _selectedDays[day] = prefs.getBool('day_$day') ?? false;
      }
    });
  }

  Future<void> _savePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', _notificationsEnabled);
    await prefs.setInt('notificationHour', _selectedTime.hour);
    await prefs.setInt('notificationMinute', _selectedTime.minute);
    for (var day in _selectedDays.keys) {
      await prefs.setBool('day_$day', _selectedDays[day]!);
    }
    _scheduleNotifications();
  }

  void _scheduleNotifications() {
    _notificationService.cancelAllNotifications();
    if (_notificationsEnabled) {
      for (var dayEntry in _selectedDays.entries) {
        if (dayEntry.value) {
          // Se o dia estiver selecionado
          _notificationService.scheduleWeeklyNotification(
            dayEntry.key, // Dia da semana (1-7)
            _selectedTime, // Horário
            'Hora do Treino! 💪',
            'Seu treino de hoje está esperando por você. Vamos nessa?',
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lembretes de Treino')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSectionTitle('Configurações Gerais'),
          SwitchListTile(
            title: const Text('Ativar Lembretes'),
            value: _notificationsEnabled,
            onChanged: (bool value) {
              setState(() {
                _notificationsEnabled = value;
              });
              _savePreferences();
            },
            secondary: const Icon(Icons.notifications_active_outlined),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Horário do Lembrete'),
          ListTile(
            leading: const Icon(Icons.access_time_outlined),
            title: const Text('Definir horário'),
            trailing: Text(
              _selectedTime.format(context),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            onTap: _pickTime,
            enabled:
                _notificationsEnabled, // Desabilita se as notificações estiverem desligadas
          ),
          const SizedBox(height: 24),
          _buildSectionTitle('Dias da Semana'),
          _buildDaySelector(),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: TextStyle(
          color: Colors.deepPurpleAccent,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> _pickTime() async {
    if (!_notificationsEnabled) return; // Não abre se estiver desabilitado
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
      _savePreferences();
    }
  }

  Widget _buildDaySelector() {
    final days = ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'];
    return Opacity(
      opacity: _notificationsEnabled
          ? 1.0
          : 0.5, // Fica esmaecido se desabilitado
      child: AbsorbPointer(
        absorbing: !_notificationsEnabled, // Impede cliques se desabilitado
        child: Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          alignment: WrapAlignment.spaceAround,
          children: List<Widget>.generate(7, (int index) {
            int dayKey =
                index + 1; // Ajusta para o formato do plugin (Segunda = 1)
            return ChoiceChip(
              label: Text(days[index]),
              selected: _selectedDays[dayKey]!,
              onSelected: (bool selected) {
                setState(() {
                  _selectedDays[dayKey] = selected;
                });
                _savePreferences();
              },
              selectedColor: Colors.deepPurpleAccent,
              labelStyle: TextStyle(
                color: _selectedDays[dayKey]! ? Colors.white : null,
              ),
            );
          }),
        ),
      ),
    );
  }
}
