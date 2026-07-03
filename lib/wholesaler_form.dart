import 'package:farm_trace/api_service.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart'; 

class WholesalerForm extends StatefulWidget {
  const WholesalerForm({super.key});

  @override
  _WholesalerFormState createState() => _WholesalerFormState();
}

class _WholesalerFormState extends State<WholesalerForm> {
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedBatchId; 
  
  final TextEditingController _deliveredTo = TextEditingController();
  final TextEditingController _quantityReceived = TextEditingController();
  final TextEditingController _packages = TextEditingController();

  final FocusNode _locationFocus = FocusNode();
  final FocusNode _quantityFocus = FocusNode();
  final FocusNode _packageFocus = FocusNode();

  List<dynamic> _availableBatches = [];
  bool _isLoading = false;
  bool _isFetchingBatches = true;

  @override
  void initState() {
    super.initState();
    _loadAvailableBatches();
  }

  @override
  void dispose() {
    _locationFocus.dispose();
    _quantityFocus.dispose();
    _packageFocus.dispose();
    super.dispose();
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
      final qty = double.tryParse(_quantityReceived.text);
      final packs = int.tryParse(_packages.text);

      if (qty == null || packs == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please ensure numbers are entered correctly.'), 
          backgroundColor: Colors.red));
        return;
      }

      setState(() => _isLoading = true);
      Map<String, dynamic> data = {
        "batch": _selectedBatchId, 
        "delivered_to": _deliveredTo.text.trim(),
        "quantity_received": qty,
        "packages": packs,
      };

      String? error = await ApiService.postWholesaler(data);
      if (mounted) {
        setState(() => _isLoading = false);
        if (error == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Wholesaler Data Saved!'), 
            backgroundColor: Colors.green));
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(error), 
            backgroundColor: Colors.red));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wholesaler Entry', style: TextStyle(color: Colors.white)), 
        backgroundColor: Colors.orange[700]
      ),
      body: _isFetchingBatches 
        ? const Center(child: CircularProgressIndicator())
        : Form(
            key: _formKey,
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16.0),
              children: [
                // --- BATCH ID DROPDOWN WITH DYNAMIC QR ---
                DropdownButtonFormField<String>(
                  value: _selectedBatchId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Select Batch ID',
                    prefixIcon: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: _selectedBatchId == null
                            ? Icon(Icons.qr_code_2, color: Colors.orange[700])
                            : QrImageView(
                                data: _selectedBatchId!,
                                version: QrVersions.auto,
                                size: 30.0,
                                eyeStyle: QrEyeStyle(
                                  eyeShape: QrEyeShape.square,
                                  color: Colors.orange[800]!,
                                ),
                                dataModuleStyle: QrDataModuleStyle(
                                  dataModuleShape: QrDataModuleShape.square,
                                  color: Colors.orange[800]!,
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
                  controller: _deliveredTo,
                  focusNode: _locationFocus,
                  decoration: const InputDecoration(
                    labelText: 'Warehouse Location', 
                    prefixIcon: Icon(Icons.warehouse), 
                    border: OutlineInputBorder()
                  ),
                  validator: (val) => val!.isEmpty ? 'Required' : null
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _quantityReceived,
                  focusNode: _quantityFocus,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Quantity Received (KGs)', 
                    prefixIcon: Icon(Icons.scale), 
                    border: OutlineInputBorder()
                  ),
                  validator: (val) => val!.isEmpty ? 'Required' : null
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _packages,
                  focusNode: _packageFocus,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Total Packages', 
                    prefixIcon: Icon(Icons.inventory), 
                    border: OutlineInputBorder()
                  ),
                  validator: (val) => val!.isEmpty ? 'Required' : null
                ),

                const SizedBox(height: 30),

                _isLoading 
                  ? const Center(child: CircularProgressIndicator()) 
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange[700], 
                        padding: const EdgeInsets.symmetric(vertical: 16)
                      ),
                      onPressed: _submitData,
                      child: const Text(
                        'Save Wholesaler Data', 
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)
                      ),
                    )
              ],
            ),
          ),
    );
  }
}