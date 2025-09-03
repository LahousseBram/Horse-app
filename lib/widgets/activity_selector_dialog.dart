import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/horse.dart';
import '../models/activity.dart';
import '../providers/horse_provider.dart';

class ActivitySelectorDialog extends StatefulWidget {
  final Horse horse;
  final DateTime date;

  const ActivitySelectorDialog({
    super.key,
    required this.horse,
    required this.date,
  });

  @override
  State<ActivitySelectorDialog> createState() => _ActivitySelectorDialogState();
}

class _ActivitySelectorDialogState extends State<ActivitySelectorDialog> {
  ActivityType? _selectedActivityType;
  final TextEditingController _notitiesController = TextEditingController();

  @override
  void dispose() {
    _notitiesController.dispose();
    super.dispose();
  }

  Color _getActivityColor(ActivityType type) {
    switch (type) {
      case ActivityType.vrij:
        return Colors.green.shade600;
      case ActivityType.trainen:
        return Colors.blue.shade600;
      case ActivityType.wedstrijd:
        return Colors.red.shade600;
      case ActivityType.longeren:
        return Colors.orange.shade600;
      case ActivityType.les:
        return Colors.purple.shade600;
    }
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

  void _saveActivity() async {
    if (_selectedActivityType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecteer een activiteit'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      await Provider.of<HorseProvider>(context, listen: false).addActivity(
        horseId: widget.horse.id,
        datum: widget.date,
        type: _selectedActivityType!,
        notities: _notitiesController.text.trim().isEmpty 
            ? null 
            : _notitiesController.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Activiteit toegevoegd voor ${widget.horse.naam}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij toevoegen activiteit: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('EEEE d MMMM yyyy', 'nl_NL');
    
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.pets,
                    color: Colors.blue.shade600,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.horse.naam,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        dateFormatter.format(widget.date),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Existing activities for this day
            Consumer<HorseProvider>(
              builder: (context, provider, child) {
                final existingActivities = provider.getActivitiesForHorseAndDate(
                  widget.horse.id, 
                  widget.date,
                );
                
                if (existingActivities.isNotEmpty) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bestaande activiteiten:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...existingActivities.map((activity) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _getActivityColor(activity.type).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _getActivityColor(activity.type).withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _getActivityIcon(activity.type),
                                color: _getActivityColor(activity.type),
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                activity.type.displayName,
                                style: TextStyle(
                                  color: _getActivityColor(activity.type),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                onPressed: () async {
                                  try {
                                    await provider.deleteActivity(activity.id);
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Activiteit verwijderd'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Fout bij verwijderen: $e'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                },
                                icon: Icon(
                                  Icons.delete,
                                  color: Colors.red.shade400,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 16),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            
            Text(
              'Nieuwe activiteit toevoegen:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 16),
            
            // Activity selection grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: ActivityType.values.length,
              itemBuilder: (context, index) {
                final activityType = ActivityType.values[index];
                final isSelected = _selectedActivityType == activityType;
                
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedActivityType = activityType;
                    });
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected 
                          ? _getActivityColor(activityType)
                          : _getActivityColor(activityType).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _getActivityColor(activityType),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getActivityIcon(activityType),
                          color: isSelected 
                              ? Colors.white 
                              : _getActivityColor(activityType),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          activityType.displayName,
                          style: TextStyle(
                            color: isSelected 
                                ? Colors.white 
                                : _getActivityColor(activityType),
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 16),
            
            // Notes field
            TextField(
              controller: _notitiesController,
              decoration: InputDecoration(
                labelText: 'Notities (optioneel)',
                hintText: 'Voeg extra informatie toe...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.blue.shade600),
                ),
              ),
              maxLines: 3,
              minLines: 1,
            ),
            
            const SizedBox(height: 24),
            
            // Action buttons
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
                  onPressed: _saveActivity,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Text('Opslaan'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}