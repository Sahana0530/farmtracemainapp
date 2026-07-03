import 'package:farm_trace/api_service.dart';
import 'package:farm_trace/batch_detail.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class BatchDashboardScreen extends StatefulWidget {
  final String? highlightId;
  const BatchDashboardScreen({super.key, this.highlightId});

  @override
  State<BatchDashboardScreen> createState() => _BatchDashboardScreenState();
}

class _BatchDashboardScreenState extends State<BatchDashboardScreen> {
  late Future<List<dynamic>> futureHarvests;

  // Mapping API crop names to local asset paths
  final Map<String, String> _cropImages = {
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

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  void _refreshData() {
    setState(() {
      futureHarvests = ApiService.getHarvests();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5F9),
      appBar: AppBar(
        title: const Text("Batch Dashboard",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshData,
          )
        ],
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
            ),
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _refreshData(),
        child: FutureBuilder<List<dynamic>>(
          future: futureHarvests,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text("Error: ${snapshot.error}"));
            }

            final List<dynamic> allCrops = snapshot.data ?? [];

            if (allCrops.isEmpty) {
              return const Center(
                  child: Text("No Batches Found",
                      style: TextStyle(color: Colors.grey)));
            }

            final displayList = widget.highlightId != null
                ? allCrops
                    .where((c) => c['batch_id'].toString() == widget.highlightId)
                    .toList()
                : allCrops;

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: displayList.length,
              itemBuilder: (context, index) {
                return _buildDashboardCard(displayList[index], context);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildDashboardCard(Map<String, dynamic> crop, BuildContext context) {
    String cropName = crop['crop_name']?.toString() ?? 'Unknown';
    String? imagePath = _cropImages[cropName];

    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => BatchDetailScreen(crop: crop))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 15,
                offset: const Offset(0, 5))
          ],
        ),
        child: Row(
          children: [
            // --- CROP IMAGE ---
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: imagePath != null
                  ? Image.asset(
                      imagePath,
                      height: 70,
                      width: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 70,
                        width: 70,
                        color: Colors.grey[200],
                        child: const Icon(Icons.image_not_supported),
                      ),
                    )
                  : Container(
                      height: 70,
                      width: 70,
                      color: Colors.green[50],
                      child: const Icon(Icons.grass, color: Colors.green),
                    ),
            ),
            const SizedBox(width: 12),
            // --- DETAILS ---
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cropName,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF2D3748))),
                  const SizedBox(height: 4),
                  Text("Batch ID:",
                      style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                  Text(crop['batch_id']?.toString() ?? 'N/A',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: Colors.black87)),
                ],
              ),
            ),
            // --- QR CODE PREVIEW ---
            Container(
              height: 55,
              width: 55,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                  color: Colors.indigo[50],
                  borderRadius: BorderRadius.circular(12)),
              child: QrImageView(
                data: crop['batch_id']?.toString() ?? 'Unknown',
                version: QrVersions.auto,
                eyeStyle: const QrEyeStyle(
                    eyeShape: QrEyeShape.square, color: Colors.indigo),
                dataModuleStyle: const QrDataModuleStyle(
                    dataModuleShape: QrDataModuleShape.square,
                    color: Colors.indigo),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}