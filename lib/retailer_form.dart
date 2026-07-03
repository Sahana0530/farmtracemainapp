import 'package:farm_trace/api_service.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart'; // Ensure this is imported

class RetailerForm extends StatefulWidget {
  const RetailerForm({super.key});

  @override
  _RetailerFormState createState() => _RetailerFormState();
}

class _RetailerFormState extends State<RetailerForm> {
  final _formKey = GlobalKey<FormState>();

  // Selection variable for the dropdown
  String? _selectedBatchId; 

  final TextEditingController _quantityAvailable = TextEditingController();
  final TextEditingController _buyPrice = TextEditingController();
  final TextEditingController _sellingPrice = TextEditingController();
  final TextEditingController _quality = TextEditingController();

  final FocusNode _qtyFocus = FocusNode();
  final FocusNode _buyFocus = FocusNode();
  final FocusNode _sellFocus = FocusNode();
  final FocusNode _qualityFocus = FocusNode();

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
    _qtyFocus.dispose();
    _buyFocus.dispose();
    _sellFocus.dispose();
    _qualityFocus.dispose();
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
      final qty = double.tryParse(_quantityAvailable.text);
      final buy = double.tryParse(_buyPrice.text);
      final sell = double.tryParse(_sellingPrice.text);

      if (qty == null || buy == null || sell == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please check your number inputs.'), 
          backgroundColor: Colors.red));
        return;
      }

      setState(() => _isLoading = true);
      Map<String, dynamic> data = {
        "batch": _selectedBatchId, 
        "quantity_available": qty,
        "buy_price": buy,
        "selling_price": sell,
        "quality": _quality.text.trim(),
      };

      String? error = await ApiService.postRetailer(data);
      if (mounted) {
        setState(() => _isLoading = false);
        if (error == null) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Retailer Data Saved!'), 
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
        title: const Text('Retailer Entry', style: TextStyle(color: Colors.white)), 
        backgroundColor: Colors.purple[700]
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
                          color: Colors.purple[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: _selectedBatchId == null
                            ? Icon(Icons.qr_code_2, color: Colors.purple[700])
                            : QrImageView(
                                data: _selectedBatchId!,
                                version: QrVersions.auto,
                                size: 30.0,
                                eyeStyle: QrEyeStyle(
                                  eyeShape: QrEyeShape.square,
                                  color: Colors.purple[800]!,
                                ),
                                dataModuleStyle: QrDataModuleStyle(
                                  dataModuleShape: QrDataModuleShape.square,
                                  color: Colors.purple[800]!,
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
                  controller: _quantityAvailable,
                  focusNode: _qtyFocus,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Quantity Available (KGs)', 
                    prefixIcon: Icon(Icons.storefront), 
                    border: OutlineInputBorder()
                  ),
                  validator: (val) => val!.isEmpty ? 'Required' : null
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _buyPrice,
                  focusNode: _buyFocus,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Buying Price', 
                    prefixIcon: Icon(Icons.currency_rupee), 
                    border: OutlineInputBorder()
                  ),
                  validator: (val) => val!.isEmpty ? 'Required' : null
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _sellingPrice,
                  focusNode: _sellFocus,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Selling Price', 
                    prefixIcon: Icon(Icons.currency_rupee), 
                    border: OutlineInputBorder()
                  ),
                  validator: (val) => val!.isEmpty ? 'Required' : null
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _quality,
                  focusNode: _qualityFocus,
                  decoration: const InputDecoration(
                    labelText: 'Final Quality Grade', 
                    prefixIcon: Icon(Icons.high_quality), 
                    border: OutlineInputBorder()
                  ),
                  validator: (val) => val!.isEmpty ? 'Required' : null
                ),

                const SizedBox(height: 30),

                _isLoading 
                  ? const Center(child: CircularProgressIndicator()) 
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple[700], 
                        padding: const EdgeInsets.symmetric(vertical: 16)
                      ),
                      onPressed: _submitData,
                      child: const Text(
                        'Publish to Storefront', 
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)
                      ),
                    )
              ],
            ),
          ),
    );
  }
}