import 'package:farm_trace/api_service.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class FarmerForm extends StatefulWidget {
  const FarmerForm({super.key});

  @override
  _FarmerFormState createState() => _FarmerFormState();
}

class _FarmerFormState extends State<FarmerForm> {
  final _formKey = GlobalKey<FormState>();

  // Focus Nodes
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _groupFocus = FocusNode();
  final FocusNode _regionFocus = FocusNode();
  final FocusNode _breedFocus = FocusNode();
  final FocusNode _quantityFocus = FocusNode();

  // Controllers
  final TextEditingController _batchId = TextEditingController();
  final TextEditingController _farmerName = TextEditingController();
  final TextEditingController _farmerGroup = TextEditingController();
  final TextEditingController _regionArea = TextEditingController();
  final TextEditingController _breed = TextEditingController();
  final TextEditingController _quantity = TextEditingController();

  String? _selectedCrop;
  String? _selectedVariety;
  String? _selectedQuality;
  String? _selectedPackaging;
  DateTime? _selectedDateHarvest;
  bool _isLoading = false;
  bool _isFetchingId = true;

  final Map<String, String> _cropData = {
    'Banana': 'assets/crops/banana.jpg',
    'Blackgram': 'assets/crops/blackgram.jpg',
    'Carrot': 'assets/crops/carrot.jpg',
    'Chickpea': 'assets/crops/checkpea.jpg',
    'Coconut': 'assets/crops/cocunut.jpg',
    'Cotton': 'assets/crops/cotton.jpg',
    'Garlic': 'assets/crops/garlic.jpg',
    'Grapes': 'assets/crops/grapes.jpg',
    'Greengram': 'assets/crops/greengram.jpg',
    'Groundnut': 'assets/crops/groundnut.jpg',
    'Maize': 'assets/crops/maize.jpg',
    'Mango': 'assets/crops/mango.jpg',
    'Onion': 'assets/crops/onion.jpg',
    'Papaya': 'assets/crops/papaya.jpg',
    'Pomegranate': 'assets/crops/pomogranate.jpg',
    'Ragi': 'assets/crops/ragi.jpg',
    'Rice': 'assets/crops/rice.jpg',
    'Sugarcane': 'assets/crops/sugarcane.jpg',
    'Sunflower Seed': 'assets/crops/sunflowerseed.jpg',
    'Tea': 'assets/crops/tea.jpg',
    'Tomato': 'assets/crops/tomato.jpg',
    'Watermelon': 'assets/crops/watermelon.jpg',
    'Wheat': 'assets/crops/wheat.jpg',
  };

  final List<String> _varietyOptions = ['Standard', 'Hybrid'];
  final List<String> _qualityOptions = ['Grade 1', 'Grade 2', 'Grade 3', 'Grade 4', 'Grade 5'];
  final List<String> _packagingOptions = [
    'Crates', 'Boxes', 'Bags / Sacks', 'Trays', 'Containers / Packs',
    'Cold Storage', 'Bulk Storage / Loose', 'Baskets'
  ];

  @override
  void initState() {
    super.initState();
    _loadNextId();
  }

  // Fetch the actual incremented ID from the server
  Future<void> _loadNextId() async {
    setState(() => _isFetchingId = true);
    String? nextId = await ApiService.getNextBatchId();
    
    if (mounted) {
      setState(() {
        if (nextId != null) {
          _batchId.text = nextId;
        } else {
          // Fallback if API fails: Generate local timestamp-based ID
          final now = DateTime.now();
          _batchId.text = "FT${now.year}${now.month}${now.day}-TEMP";
        }
        _isFetchingId = false;
      });
    }
  }

  @override
  void dispose() {
    _batchId.dispose();
    _farmerName.dispose();
    _farmerGroup.dispose();
    _regionArea.dispose();
    _breed.dispose();
    _quantity.dispose();
    _nameFocus.dispose();
    _groupFocus.dispose();
    _regionFocus.dispose();
    _breedFocus.dispose();
    _quantityFocus.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) setState(() => _selectedDateHarvest = picked);
  }

  Future<void> _submitData() async {
  if (_formKey.currentState!.validate()) {
    if (_selectedDateHarvest == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please select a harvest date'),
          backgroundColor: Colors.red));
      return;
    }
    setState(() => _isLoading = true);

    // Prepare data - We don't send batch_id here so Django can generate it
    Map<String, dynamic> data = {
      "farmer_name": _farmerName.text.trim(),
      "farmer_group": _farmerGroup.text.trim(),
      "From_Region_Area": _regionArea.text.trim(),
      "crop_name": _selectedCrop,
      "variety": _selectedVariety,
      "breed": _breed.text.trim().isEmpty ? null : _breed.text.trim(),
      "date_of_harvest": _selectedDateHarvest!.toString().split(" ")[0],
      "quantity_kgs": double.tryParse(_quantity.text) ?? 0.0,
      "quality_status": _selectedQuality,
      "packaging_detail": _selectedPackaging
    };

    // Use the method that returns the full JSON response
    final result = await ApiService.postHarvestWithResponse(data);

    if (mounted) {
      setState(() => _isLoading = false);
      
      if (result is Map<String, dynamic> && result.containsKey('batch_id')) {
        // Success! Show the user the actual Batch ID generated by the DB
        _showSuccessDialog(result['batch_id']);
      } else {
        // Error! Result is likely the error string
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result.toString()), backgroundColor: Colors.red));
      }
    }
  }
}

// Add this helper method inside _FarmerFormState to show the message
void _showSuccessDialog(String batchId) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text("Harvest Saved!"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Your automated Batch ID is:"),
            const SizedBox(height: 10),
            SelectableText(
              batchId,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 150,
              width: 150,
              child: QrImageView(data: batchId, version: QrVersions.auto),
            )
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context, true); // Go back to Dashboard
            },
            child: const Text("OK"),
          )
        ],
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Harvest', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadNextId, // Allow manual refresh of ID
          )
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // --- BATCH ID WITH DYNAMIC QR PREVIEW ---
            // TextFormField(
            //   controller: _batchId,
            //   readOnly: true,
            //   style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
            //   decoration: InputDecoration(
            //     labelText: _isFetchingId ? 'Fetching ID...' : 'Auto-Incremented Batch ID',
            //     prefixIcon: Padding(
            //       padding: const EdgeInsets.all(8.0),
            //       child: Container(
            //         width: 45,
            //         height: 45,
            //         decoration: BoxDecoration(
            //           color: Colors.white,
            //           borderRadius: BorderRadius.circular(8),
            //           border: Border.all(color: Colors.green.withOpacity(0.3)),
            //         ),
            //         // Show QR Code of the ID immediately
            //         child: _isFetchingId 
            //             ? const Padding(
            //                 padding: EdgeInsets.all(8.0),
            //                 child: CircularProgressIndicator(strokeWidth: 2),
            //               )
            //             : QrImageView(
            //                 data: _batchId.text,
            //                 version: QrVersions.auto,
            //                 size: 40.0,
            //               ),
            //       ),
            //     ),
            //     filled: true,
            //     fillColor: Colors.green[50],
            //     border: const OutlineInputBorder(),
            //   ),
            // ),
            // const SizedBox(height: 20),

            // FARMER NAME
            TextFormField(
              controller: _farmerName,
              focusNode: _nameFocus,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                  labelText: 'Farmer Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder()),
              validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // FARMER GROUP
            TextFormField(
              controller: _farmerGroup,
              focusNode: _groupFocus,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                  labelText: 'Farmer Group',
                  prefixIcon: Icon(Icons.group),
                  border: OutlineInputBorder()),
              validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // REGION
            TextFormField(
              controller: _regionArea,
              focusNode: _regionFocus,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                  labelText: 'Region / Area',
                  prefixIcon: Icon(Icons.map),
                  border: OutlineInputBorder()),
              validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // CROP DROPDOWN
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                  labelText: 'Crop Name',
                  prefixIcon: Icon(Icons.grass),
                  border: OutlineInputBorder()),
              value: _selectedCrop,
              items: _cropData.entries.map((entry) {
                return DropdownMenuItem<String>(
                  value: entry.key,
                  child: Row(
                    children: [
                      Image.asset(entry.value, width: 20, height: 20, fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => const Icon(Icons.image, size: 20)),
                      const SizedBox(width: 10),
                      Text(entry.key),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedCrop = val),
              validator: (val) => val == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // VARIETY
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                  labelText: 'Variety',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder()),
              value: _selectedVariety,
              items: _varietyOptions
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedVariety = val),
              validator: (val) => val == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // BREED
            TextFormField(
              controller: _breed,
              focusNode: _breedFocus,
              decoration: const InputDecoration(
                  labelText: 'Breed (Optional)',
                  prefixIcon: Icon(Icons.pets),
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),

            // DATE PICKER
            ListTile(
              tileColor: Colors.grey[50],
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                  side: const BorderSide(color: Colors.grey)),
              leading: const Icon(Icons.calendar_today, color: Colors.green),
              title: Text(_selectedDateHarvest == null
                  ? 'Select Harvest Date'
                  : 'Date: ${_selectedDateHarvest!.toString().split(" ")[0]}'),
              onTap: () => _selectDate(context),
            ),
            const SizedBox(height: 16),

            // QUANTITY
            TextFormField(
              controller: _quantity,
              focusNode: _quantityFocus,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'Total Quantity (KGs)',
                  prefixIcon: Icon(Icons.scale),
                  border: OutlineInputBorder()),
              validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // QUALITY
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                  labelText: 'Quality Status',
                  prefixIcon: Icon(Icons.star),
                  border: OutlineInputBorder()),
              value: _selectedQuality,
              items: _qualityOptions
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedQuality = val),
              validator: (val) => val == null ? 'Required' : null,
            ),
            const SizedBox(height: 16),

            // PACKAGING
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                  labelText: 'Packaging Detail',
                  prefixIcon: Icon(Icons.inventory_2),
                  border: OutlineInputBorder()),
              value: _selectedPackaging,
              items: _packagingOptions
                  .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedPackaging = val),
              validator: (val) => val == null ? 'Required' : null,
            ),
            const SizedBox(height: 30),

            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                    onPressed: _submitData,
                    child: const Text('Save Harvest',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                  ),
          ],
        ),
      ),
    );
  }
}