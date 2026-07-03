import 'package:farm_trace/api_service.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart'; // Ensure this is imported

class LogisticsForm extends StatefulWidget {
  const LogisticsForm({super.key});

  @override
  _LogisticsFormState createState() => _LogisticsFormState();
}

class _LogisticsFormState extends State<LogisticsForm> {
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedBatchId; 
  final TextEditingController _transportMode = TextEditingController();
  final TextEditingController _loadedFrom = TextEditingController();
  final TextEditingController _dispatchDestination = TextEditingController();
  final TextEditingController _deliveredTo = TextEditingController(); 
  final TextEditingController _timeTaken = TextEditingController();
  final TextEditingController _storageInTransport = TextEditingController();

  List<dynamic> _availableBatches = [];
  bool _isLoading = false;
  bool _isFetchingBatches = true;

  @override
  void initState() {
    super.initState();
    _loadAvailableBatches();
  }

  Future<void> _loadAvailableBatches() async {
    try {
      final data = await ApiService.getHarvests(); 
      setState(() {
        _availableBatches = data;
        _isFetchingBatches = false;
      });
    } catch (e) {
      setState(() => _isFetchingBatches = false);
    }
  }

  Future<void> _submitData() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      Map<String, dynamic> data = {
        "batch": _selectedBatchId,
        "mode_of_transport": _transportMode.text.trim(),
        "loaded_from": _loadedFrom.text.trim(),
        "dispatch_destination": _dispatchDestination.text.trim(),
        "delivered_to": _deliveredTo.text.trim().isEmpty ? null : _deliveredTo.text.trim(),
        "time_taken": _timeTaken.text.trim(),
        "storage_in_transport": _storageInTransport.text.trim()
      };

      String? error = await ApiService.postLogistics(data);
      if (mounted) {
        setState(() => _isLoading = false);
        if (error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Transit Record Saved!'), backgroundColor: Colors.blue)
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error), backgroundColor: Colors.red)
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Logistics', style: TextStyle(color: Colors.white)), 
        backgroundColor: Colors.blue[700]
      ),
      body: _isFetchingBatches 
        ? const Center(child: CircularProgressIndicator())
        : Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                // --- BATCH ID DROPDOWN WITH DYNAMIC QR CODE ---
                DropdownButtonFormField<String>(
                  value: _selectedBatchId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Select Batch ID',
                    // This replaces the prefixIcon with a dynamic QR code
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: _selectedBatchId == null
                            ? const Icon(Icons.qr_code_2, color: Colors.blue)
                            : QrImageView(
                                data: _selectedBatchId!,
                                version: QrVersions.auto,
                                size: 30.0,
                                gapless: false,
                                eyeStyle: const QrEyeStyle(
                                  eyeShape: QrEyeShape.square,
                                  color: Colors.blue,
                                ),
                                dataModuleStyle: const QrDataModuleStyle(
                                  dataModuleShape: QrDataModuleShape.square,
                                  color: Colors.blue,
                                ),
                              ),
                      ),
                    ),
                    border: const OutlineInputBorder(),
                  ),
                  items: _availableBatches.map((batch) {
                    return DropdownMenuItem<String>(
                      value: batch['batch_id'].toString(),
                      child: Text("${batch['batch_id']} (${batch['crop_name']})"),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _selectedBatchId = val),
                  validator: (val) => val == null ? 'Please select a batch' : null,
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _transportMode, 
                  decoration: const InputDecoration(labelText: 'Transport Mode', prefixIcon: Icon(Icons.directions_bus), border: OutlineInputBorder()), 
                  validator: (val) => val!.isEmpty ? 'Required' : null
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _loadedFrom, 
                  decoration: const InputDecoration(labelText: 'Loaded From', prefixIcon: Icon(Icons.location_on), border: OutlineInputBorder()), 
                  validator: (val) => val!.isEmpty ? 'Required' : null
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _dispatchDestination, 
                  decoration: const InputDecoration(labelText: 'Destination', prefixIcon: Icon(Icons.flag), border: OutlineInputBorder()), 
                  validator: (val) => val!.isEmpty ? 'Required' : null
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _deliveredTo, 
                  decoration: const InputDecoration(labelText: 'Delivered To (Optional)', prefixIcon: Icon(Icons.check_circle_outline), border: OutlineInputBorder())
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _timeTaken, 
                  decoration: const InputDecoration(labelText: 'Time Taken / Status', prefixIcon: Icon(Icons.timer), border: OutlineInputBorder()), 
                  validator: (val) => val!.isEmpty ? 'Required' : null
                ),
                const SizedBox(height: 16),
                
                TextFormField(
                  controller: _storageInTransport, 
                  decoration: const InputDecoration(labelText: 'Storage Condition', prefixIcon: Icon(Icons.ac_unit), border: OutlineInputBorder()), 
                  validator: (val) => val!.isEmpty ? 'Required' : null
                ),
                
                const SizedBox(height: 30),
                
                _isLoading 
                  ? const Center(child: CircularProgressIndicator()) 
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700], 
                        padding: const EdgeInsets.symmetric(vertical: 16)
                      ),
                      onPressed: _submitData,
                      child: const Text('Save Transit Data', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    )
              ],
            ),
          ),
    );
  }
}