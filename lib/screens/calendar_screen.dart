import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/horse_provider.dart';
import '../models/horse.dart';
import '../models/activity.dart';
import '../models/appointment.dart';
import '../widgets/activity_selector_dialog.dart';
import '../screens/horse_management_screen.dart';
import '../screens/appointments_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _currentWeekStart = DateTime.now();
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _currentWeekStart = _getWeekStart(DateTime.now());
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  DateTime _getWeekStart(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  void _loadData() {
    final provider = Provider.of<HorseProvider>(context, listen: false);
    final weekEnd = _currentWeekStart.add(const Duration(days: 6));
    
    provider.loadHorses();
    provider.loadActivities(startDate: _currentWeekStart, endDate: weekEnd);
    provider.loadAppointments(startDate: _currentWeekStart, endDate: weekEnd);
  }

  void _previousWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.subtract(const Duration(days: 7));
    });
    _loadData();
  }

  void _nextWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(const Duration(days: 7));
    });
    _loadData();
  }

  void _goToCurrentWeek() {
    setState(() {
      _currentWeekStart = _getWeekStart(DateTime.now());
    });
    _loadData();
  }

  Widget _buildWeekHeader() {
    final weekEnd = _currentWeekStart.add(const Duration(days: 6));
    final dateFormat = DateFormat('d MMM', 'nl_NL');
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.deepOrange.shade600,
            Colors.amber.shade500,
            Colors.orange.shade400,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.deepOrange.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.amber.withOpacity(0.2),
            blurRadius: 40,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  onPressed: _previousWeek,
                  icon: const Icon(Icons.chevron_left, color: Colors.white, size: 28),
                ),
              ),
              Text(
                '${dateFormat.format(_currentWeekStart)} - ${dateFormat.format(weekEnd)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: _goToCurrentWeek,
                      icon: const Icon(Icons.today, color: Colors.white, size: 28),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: _nextWeek,
                      icon: const Icon(Icons.chevron_right, color: Colors.white, size: 28),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDayHeaders(),
        ],
      ),
    );
  }

  Widget _buildDayHeaders() {
    const dayNames = ['Ma', 'Di', 'Wo', 'Do', 'Vr', 'Za', 'Zo'];
    
    return Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(
            'Paarden',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        Expanded(
          child: Row(
            children: List.generate(7, (index) {
              final date = _currentWeekStart.add(Duration(days: index));
              final isToday = DateTime.now().day == date.day &&
                  DateTime.now().month == date.month &&
                  DateTime.now().year == date.year;
              
              return Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isToday ? Colors.white.withOpacity(0.2) : null,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        dayNames[index],
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  void _showActivitySelector(Horse horse, DateTime date) {
    showDialog(
      context: context,
      builder: (context) => ActivitySelectorDialog(
        horse: horse,
        date: date,
      ),
    );
  }

  Widget _buildHorseRow(Horse horse) {
    final horseIndex = context.read<HorseProvider>().horses.indexOf(horse);
    final horseColors = [
      [Colors.pink.shade400, Colors.pink.shade200],
      [Colors.purple.shade400, Colors.purple.shade200],
      [Colors.indigo.shade400, Colors.indigo.shade200],
      [Colors.teal.shade400, Colors.teal.shade200],
      [Colors.green.shade400, Colors.green.shade200],
      [Colors.amber.shade400, Colors.amber.shade200],
    ];
    
    final colorPair = horseColors[horseIndex % horseColors.length];
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, colorPair[1]],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorPair[0].withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
        border: Border.all(
          color: colorPair[0].withOpacity(0.4),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 120,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: colorPair[0],
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: colorPair[0].withOpacity(0.4),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.pets,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        horse.naam,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: colorPair[0].withOpacity(0.8),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: colorPair[0].withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    '${horse.kleur} ${horse.ras}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.cake_outlined,
                      size: 14,
                      color: colorPair[0],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${horse.leeftijd} jaar',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: List.generate(7, (index) {
                final date = _currentWeekStart.add(Duration(days: index));
                return Expanded(
                  child: _buildDayCell(horse, date),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCell(Horse horse, DateTime date) {
    return Consumer<HorseProvider>(
      builder: (context, provider, child) {
        final activities = provider.getActivitiesForHorseAndDate(horse.id, date);
        final appointments = provider.getAppointmentsForHorseAndDate(horse.id, date);
        
        final horseIndex = provider.horses.indexOf(horse);
        final horseColors = [
          [Colors.pink.shade400, Colors.pink.shade200],
          [Colors.purple.shade400, Colors.purple.shade200],
          [Colors.indigo.shade400, Colors.indigo.shade200],
          [Colors.teal.shade400, Colors.teal.shade200],
          [Colors.green.shade400, Colors.green.shade200],
          [Colors.amber.shade400, Colors.amber.shade200],
        ];
        final colorPair = horseColors[horseIndex % horseColors.length];
        
        final hasItems = activities.isNotEmpty || appointments.isNotEmpty;
        
        return GestureDetector(
          onTap: () => _showActivitySelector(horse, date),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 90,
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              gradient: hasItems 
                ? LinearGradient(
                    colors: [
                      colorPair[1],
                      Colors.white,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  )
                : LinearGradient(
                    colors: [
                      Colors.grey.shade50,
                      Colors.white,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hasItems 
                  ? colorPair[0].withOpacity(0.4)
                  : Colors.grey.shade300,
                width: hasItems ? 2 : 1,
              ),
              boxShadow: hasItems
                ? [
                    BoxShadow(
                      color: colorPair[0].withOpacity(0.2),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (activities.isNotEmpty) ...[
                  for (final activity in activities.take(2))
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 1),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            _getActivityColor(activity.type),
                            _getActivityColor(activity.type).withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: _getActivityColor(activity.type).withOpacity(0.4),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getActivityIcon(activity.type),
                            size: 10,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            activity.type.displayName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (activities.length > 2)
                    Text(
                      '+${activities.length - 2} meer',
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.grey.shade600,
                      ),
                    ),
                ],
                if (appointments.isNotEmpty) ...[
                  for (final appointment in appointments.take(1))
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 1),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getAppointmentColor(appointment.type),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getAppointmentIcon(appointment.type),
                            size: 10,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              appointment.type.displayName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                if (activities.isEmpty && appointments.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.grey.shade300,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Icon(
                      Icons.add_circle_outline,
                      color: Colors.grey.shade500,
                      size: 20,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getActivityIcon(ActivityType type) {
    switch (type) {
      case ActivityType.vrij:
        return Icons.grass;
      case ActivityType.trainen:
        return Icons.fitness_center;
      case ActivityType.wedstrijd:
        return Icons.emoji_events;
      case ActivityType.longeren:
        return Icons.refresh;
      case ActivityType.les:
        return Icons.school;
    }
  }

  Color _getActivityColor(ActivityType type) {
    switch (type) {
      case ActivityType.vrij:
        return Colors.green.shade500;
      case ActivityType.trainen:
        return Colors.blue.shade500;
      case ActivityType.wedstrijd:
        return Colors.red.shade500;
      case ActivityType.longeren:
        return Colors.orange.shade500;
      case ActivityType.les:
        return Colors.purple.shade500;
    }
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Column(
          children: [
            _buildWeekHeader(),
            Expanded(
              child: Consumer<HorseProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.horses.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.pets,
                            size: 80,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Geen paarden gevonden',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Voeg je eerste paard toe om te beginnen',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const HorseManagementScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.add),
                            label: const Text('Paard Toevoegen'),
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

                  return SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: provider.horses.map((horse) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _buildHorseRow(horse),
                        );
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.orange.shade50],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.deepOrange.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: Colors.deepOrange.shade600,
          unselectedItemColor: Colors.grey.shade500,
          currentIndex: 0,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          items: [
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.shade600,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepOrange.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(Icons.calendar_today, color: Colors.white, size: 20),
              ),
              activeIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.shade600,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepOrange.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.calendar_today, color: Colors.white, size: 20),
              ),
              label: 'Kalender',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.pets, color: Colors.grey.shade600, size: 20),
              ),
              activeIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.shade600,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepOrange.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.pets, color: Colors.white, size: 20),
              ),
              label: 'Paarden',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.event_note, color: Colors.grey.shade600, size: 20),
              ),
              activeIcon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepOrange.shade600,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepOrange.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(Icons.event_note, color: Colors.white, size: 20),
              ),
              label: 'Afspraken',
            ),
          ],
        onTap: (index) {
          switch (index) {
            case 1:
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const HorseManagementScreen(),
                ),
              );
              break;
            case 2:
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AppointmentsScreen(),
                ),
              );
              break;
          }
        },
      ),
    );
  }
}