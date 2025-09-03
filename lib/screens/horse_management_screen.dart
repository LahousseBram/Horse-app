import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/horse_provider.dart';
import '../models/horse.dart';

class HorseManagementScreen extends StatefulWidget {
  final Horse? horse;
  
  const HorseManagementScreen({super.key, this.horse});

  @override
  State<HorseManagementScreen> createState() => _HorseManagementScreenState();
}

class _HorseManagementScreenState extends State<HorseManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _naamController = TextEditingController();
  final _kleurController = TextEditingController();
  final _rasController = TextEditingController();
  final _hoefsmidController = TextEditingController();
  final _dierenarsController = TextEditingController();
  final _tandartsController = TextEditingController();
  
  DateTime? _geboortedatum;
  String? _afbeeldingPath;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.horse != null) {
      _populateFields();
    }
  }

  void _populateFields() {
    final horse = widget.horse!;
    _naamController.text = horse.naam;
    _kleurController.text = horse.kleur;
    _rasController.text = horse.ras;
    _hoefsmidController.text = horse.hoefsmidNummer ?? '';
    _dierenarsController.text = horse.dierenartsnummer ?? '';
    _tandartsController.text = horse.tandartsNummer ?? '';
    _geboortedatum = horse.geboortedatum;
    _afbeeldingPath = horse.afbeelding;
  }

  @override
  void dispose() {
    _naamController.dispose();
    _kleurController.dispose();
    _rasController.dispose();
    _hoefsmidController.dispose();
    _dierenarsController.dispose();
    _tandartsController.dispose();
    super.dispose();
  }

  Future<void> _selectImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );
      
      if (image != null) {
        setState(() {
          _afbeeldingPath = image.path;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fout bij selecteren afbeelding: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _geboortedatum ?? DateTime.now().subtract(const Duration(days: 365 * 5)),
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
      locale: const Locale('nl', 'NL'),
    );
    
    if (picked != null && picked != _geboortedatum) {
      setState(() {
        _geboortedatum = picked;
      });
    }
  }

  Future<void> _savePaard() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_geboortedatum == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecteer een geboortedatum'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final provider = Provider.of<HorseProvider>(context, listen: false);
      
      if (widget.horse == null) {
        // Add new horse
        await provider.addHorse(
          naam: _naamController.text.trim(),
          kleur: _kleurController.text.trim(),
          ras: _rasController.text.trim(),
          geboortedatum: _geboortedatum!,
          afbeelding: _afbeeldingPath,
          hoefsmidNummer: _hoefsmidController.text.trim().isEmpty 
              ? null 
              : _hoefsmidController.text.trim(),
          dierenartsnummer: _dierenarsController.text.trim().isEmpty 
              ? null 
              : _dierenarsController.text.trim(),
          tandartsNummer: _tandartsController.text.trim().isEmpty 
              ? null 
              : _tandartsController.text.trim(),
        );
      } else {
        // Update existing horse
        final updatedHorse = widget.horse!.copyWith(
          naam: _naamController.text.trim(),
          kleur: _kleurController.text.trim(),
          ras: _rasController.text.trim(),
          geboortedatum: _geboortedatum!,
          afbeelding: _afbeeldingPath,
          hoefsmidNummer: _hoefsmidController.text.trim().isEmpty 
              ? null 
              : _hoefsmidController.text.trim(),
          dierenartsnummer: _dierenarsController.text.trim().isEmpty 
              ? null 
              : _dierenarsController.text.trim(),
          tandartsNummer: _tandartsController.text.trim().isEmpty 
              ? null 
              : _tandartsController.text.trim(),
        );
        
        await provider.updateHorse(updatedHorse);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.horse == null 
                ? 'Paard succesvol toegevoegd!' 
                : 'Paard succesvol bijgewerkt!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fout bij opslaan: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          widget.horse == null ? 'Nieuw Paard' : 'Paard Bewerken',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.blue.shade600,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Horse image section
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _selectImage,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(60),
                          border: Border.all(
                            color: Colors.blue.shade300,
                            width: 3,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(57),
                          child: _afbeeldingPath != null
                              ? Image.file(
                                  File(_afbeeldingPath!),
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(
                                      Icons.pets,
                                      size: 60,
                                      color: Colors.grey.shade500,
                                    );
                                  },
                                )
                              : Icon(
                                  Icons.add_a_photo,
                                  size: 40,
                                  color: Colors.grey.shade500,
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tik om foto toe te voegen',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Basic Information Section
              _buildSectionTitle('Basisgegevens'),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _naamController,
                label: 'Naam',
                icon: Icons.pets,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Naam is verplicht';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _kleurController,
                      label: 'Kleur',
                      icon: Icons.palette,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Kleur is verplicht';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      controller: _rasController,
                      label: 'Ras',
                      icon: Icons.category,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Ras is verplicht';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Birth date field
              GestureDetector(
                onTap: _selectDate,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.cake,
                        color: Colors.blue.shade600,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _geboortedatum == null
                              ? 'Selecteer geboortedatum'
                              : DateFormat('dd MMMM yyyy', 'nl_NL').format(_geboortedatum!),
                          style: TextStyle(
                            fontSize: 16,
                            color: _geboortedatum == null 
                                ? Colors.grey.shade600 
                                : Colors.black87,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.calendar_today,
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Contact Information Section
              _buildSectionTitle('Contactgegevens'),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _hoefsmidController,
                label: 'Hoefsmid nummer (optioneel)',
                icon: Icons.hardware,
                keyboardType: TextInputType.phone,
              ),
              
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _dierenarsController,
                label: 'Dierenarts nummer (optioneel)',
                icon: Icons.medical_services,
                keyboardType: TextInputType.phone,
              ),
              
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _tandartsController,
                label: 'Tandarts nummer (optioneel)',
                icon: Icons.healing,
                keyboardType: TextInputType.phone,
              ),
              
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(color: Colors.grey.shade400),
                ),
                child: Text(
                  'Annuleren',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: _isLoading ? null : _savePaard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        widget.horse == null ? 'Toevoegen' : 'Bijwerken',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blue.shade600),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade600, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(16),
      ),
      validator: validator,
      keyboardType: keyboardType,
    );
  }
}