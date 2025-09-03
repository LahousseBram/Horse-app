import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/horse_provider.dart';
import '../models/horse.dart';
import '../models/appointment.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final provider = Provider.of<HorseProvider>(context, listen: false);
    provider.loadHorses();
    provider.loadAppointments();
  }

  void _showAddAppointmentDialog() {
    showDialog(
      context: context,
      builder: (context) => const _AddAppointmentDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Afspraken',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue.shade600,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _showAddAppointmentDialog,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Consumer<HorseProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.appointments.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.event_note,
                    size: 80,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Geen afspraken gevonden',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Voeg een afspraak toe om te beginnen',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _showAddAppointmentDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Afspraak Toevoegen'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            );
          }

          // Group appointments by date
          final groupedAppointments = <DateTime, List<Appointment>>{};
          for (final appointment in provider.appointments) {
            final dateKey = DateTime(
              appointment.datum.year,
              appointment.datum.month,
              appointment.datum.day,
            );
            groupedAppointments.putIfAbsent(dateKey, () => []).add(appointment);
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: groupedAppointments.length,
            itemBuilder: (context, index) {
              final date = groupedAppointments.keys.elementAt(index);
              final appointments = groupedAppointments[date]!;
              
              return _buildDateSection(context, date, appointments, provider);
            },
          );
        },
      ),
    );
  }

  Widget _buildDateSection(
    BuildContext context,
    DateTime date,
    List<Appointment> appointments,
    HorseProvider provider,
  ) {
    final dateFormatter = DateFormat('EEEE d MMMM yyyy', 'nl_NL');
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.blue.shade600,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            dateFormatter.format(date),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ...appointments.map((appointment) {
          return _buildAppointmentCard(context, appointment, provider);
        }).toList(),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildAppointmentCard(
    BuildContext context,
    Appointment appointment,
    HorseProvider provider,
  ) {
    final horse = provider.horses.firstWhere(
      (h) => h.id == appointment.horseId,
      orElse: () => Horse(
        id: '',
        naam: 'Onbekend paard',
        kleur: '',
        ras: '',
        geboortedatum: DateTime.now(),
        aangemaaktOp: DateTime.now(),
        bijgewerktOp: DateTime.now(),
      ),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getAppointmentColor(appointment.type).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getAppointmentIcon(appointment.type),
                color: _getAppointmentColor(appointment.type),
                size: 24,
              ),
            ),
            
            const SizedBox(width: 16),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        appointment.type.displayName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        DateFormat('HH:mm').format(appointment.datum),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    horse.naam,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  if (appointment.persoonNaam != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      appointment.persoonNaam!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                  if (appointment.notities != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        appointment.notities!,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'delete') {
                  _showDeleteDialog(context, appointment, provider);
                }
              },
              itemBuilder: (BuildContext context) => [
                const PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Verwijderen', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
              child: Icon(
                Icons.more_vert,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getAppointmentColor(AppointmentType type) {
    switch (type) {
      case AppointmentType.hoefsmid:
        return Colors.brown.shade600;
      case AppointmentType.dierenarts:
        return Colors.red.shade600;
      case AppointmentType.tandarts:
        return Colors.teal.shade600;
      case AppointmentType.andere:
        return Colors.grey.shade600;
    }
  }

  IconData _getAppointmentIcon(AppointmentType type) {
    switch (type) {
      case AppointmentType.hoefsmid:
        return Icons.hardware;
      case AppointmentType.dierenarts:
        return Icons.medical_services;
      case AppointmentType.tandarts:
        return Icons.healing;
      case AppointmentType.andere:
        return Icons.event;
    }
  }

  void _showDeleteDialog(
    BuildContext context,
    Appointment appointment,
    HorseProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Afspraak Verwijderen'),
        content: Text(
          'Weet je zeker dat je deze ${appointment.type.displayName.toLowerCase()} afspraak wilt verwijderen?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Annuleren',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await provider.deleteAppointment(appointment.id);
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Afspraak is verwijderd'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Fout bij verwijderen: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Verwijderen'),
          ),
        ],
      ),
    );
  }
}

class _AddAppointmentDialog extends StatefulWidget {
  const _AddAppointmentDialog();

  @override
  State<_AddAppointmentDialog> createState() => _AddAppointmentDialogState();
}

class _AddAppointmentDialogState extends State<_AddAppointmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _persoonController = TextEditingController();
  final _telefoonController = TextEditingController();
  final _notitiesController = TextEditingController();
  
  Horse? _selectedHorse;
  AppointmentType? _selectedType;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void dispose() {
    _persoonController.dispose();
    _telefoonController.dispose();
    _notitiesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('nl', 'NL'),
    );
    
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _saveAppointment() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedHorse == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecteer een paard'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecteer een type afspraak'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecteer een datum'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final DateTime appointmentDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime?.hour ?? 9,
      _selectedTime?.minute ?? 0,
    );

    try {
      await Provider.of<HorseProvider>(context, listen: false).addAppointment(
        horseId: _selectedHorse!.id,
        datum: appointmentDateTime,
        type: _selectedType!,
        persoonNaam: _persoonController.text.trim().isEmpty 
            ? null 
            : _persoonController.text.trim(),
        telefoonnummer: _telefoonController.text.trim().isEmpty 
            ? null 
            : _telefoonController.text.trim(),
        notities: _notitiesController.text.trim().isEmpty 
            ? null 
            : _notitiesController.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Afspraak toegevoegd'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij toevoegen afspraak: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Nieuwe Afspraak',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Horse selection
              Consumer<HorseProvider>(
                builder: (context, provider, child) {
                  return DropdownButtonFormField<Horse>(
                    value: _selectedHorse,
                    decoration: InputDecoration(
                      labelText: 'Paard',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: provider.horses.map((horse) {
                      return DropdownMenuItem(
                        value: horse,
                        child: Text(horse.naam),
                      );
                    }).toList(),
                    onChanged: (horse) {
                      setState(() {
                        _selectedHorse = horse;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Selecteer een paard';
                      }
                      return null;
                    },
                  );
                },
              ),
              
              const SizedBox(height: 16),
              
              // Appointment type selection
              DropdownButtonFormField<AppointmentType>(
                value: _selectedType,
                decoration: InputDecoration(
                  labelText: 'Type Afspraak',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: AppointmentType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.displayName),
                  );
                }).toList(),
                onChanged: (type) {
                  setState(() {
                    _selectedType = type;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Selecteer een type afspraak';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              // Date and time selection
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _selectDate,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _selectedDate == null
                              ? 'Selecteer datum'
                              : DateFormat('dd/MM/yyyy').format(_selectedDate!),
                          style: TextStyle(
                            color: _selectedDate == null 
                                ? Colors.grey.shade600 
                                : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: _selectTime,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _selectedTime == null
                              ? 'Selecteer tijd'
                              : _selectedTime!.format(context),
                          style: TextStyle(
                            color: _selectedTime == null 
                                ? Colors.grey.shade600 
                                : Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Person name
              TextFormField(
                controller: _persoonController,
                decoration: InputDecoration(
                  labelText: 'Persoon naam (optioneel)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Phone number
              TextFormField(
                controller: _telefoonController,
                decoration: InputDecoration(
                  labelText: 'Telefoonnummer (optioneel)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.phone,
              ),
              
              const SizedBox(height: 16),
              
              // Notes
              TextFormField(
                controller: _notitiesController,
                decoration: InputDecoration(
                  labelText: 'Notities (optioneel)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 3,
                minLines: 1,
              ),
              
              const SizedBox(height: 24),
              
              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Annuleren',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _saveAppointment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Opslaan'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}