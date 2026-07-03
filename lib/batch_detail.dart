import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class BatchDetailScreen extends StatelessWidget {
  final Map<String, dynamic> crop;
  const BatchDetailScreen({super.key, required this.crop});

  final Map<String, String> _cropImages = const {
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

  String _formatDateTime(dynamic timestamp) {
    if (timestamp == null) return "N/A";
    try {
      DateTime dt = DateTime.parse(timestamp.toString());
      return "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return timestamp.toString().split('.').first.replaceAll('T', ' ');
    }
  }

  List<dynamic> _getSafeList(dynamic data) {
    if (data == null) return <dynamic>[];
    if (data is List) return data;
    return <dynamic>[];
  }

  Map<String, dynamic> _getStatus(Map<String, dynamic> crop) {
    if (_getSafeList(crop['retailer_data']).isNotEmpty) {
      return {"text": "RETAIL READY", "color": Colors.purple, "icon": Icons.storefront};
    } else if (_getSafeList(crop['wholesaler_data']).isNotEmpty) {
      return {"text": "IN WAREHOUSE", "color": Colors.orange, "icon": Icons.warehouse};
    } else if (_getSafeList(crop['logistics']).isNotEmpty) {
      return {"text": "IN TRANSIT", "color": Colors.blue, "icon": Icons.local_shipping};
    } else {
      return {"text": "HARVESTED", "color": Colors.green, "icon": Icons.agriculture};
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = _getStatus(crop);
    Color themeColor = status['color'];
    String cropName = crop['crop_name']?.toString() ?? 'Crop Detail';
    String? imagePath = _cropImages[cropName];

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: themeColor,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(cropName,
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(blurRadius: 10, color: Colors.black45)])),
              centerTitle: true,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  if (imagePath != null)
                    Image.asset(imagePath, fit: BoxFit.cover)
                  else
                    Container(color: themeColor),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black.withOpacity(0.3), Colors.transparent, Colors.black.withOpacity(0.7)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildStatusChip(status, themeColor),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatItem(context, "Quantity", "${crop['quantity_kgs']} kg", Icons.scale),
                      _buildStatItem(context, "Batch ID", "${crop['batch_id']}", Icons.qr_code, qrData: crop['batch_id']?.toString()),
                      _buildStatItem(context, "Farmer", "${crop['farmer_name']}".split(' ').first, Icons.person),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Divider(thickness: 1),
                  ),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text("SUPPLY CHAIN JOURNEY",
                        style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1.2)),
                  ),
                  const SizedBox(height: 20),
                  _buildSupplyChainFlow(context),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStatusChip(Map<String, dynamic> status, Color themeColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
          color: themeColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: themeColor.withOpacity(0.3))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status['icon'], color: themeColor, size: 20),
          const SizedBox(width: 8),
          Text(status['text'], style: TextStyle(color: themeColor, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, IconData icon, {String? qrData}) {
    return Column(
      children: [
        qrData != null
            ? GestureDetector(
                onTap: () => _showQrModal(context, qrData, value),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.indigo.withOpacity(0.2)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                  ),
                  child: QrImageView(
                    data: qrData,
                    version: QrVersions.auto,
                    size: 50,
                    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.indigo),
                  ),
                ),
              )
            : CircleAvatar(
                backgroundColor: Colors.grey[100],
                radius: 25,
                child: Icon(icon, color: Colors.blueGrey, size: 24),
              ),
        const SizedBox(height: 8),
        SelectableText(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 11)),
      ],
    );
  }

  void _showQrModal(BuildContext context, String data, String batch) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Batch QR Code", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 20),
              SizedBox(
                width: 200,
                height: 200,
                child: QrImageView(
                  data: data,
                  version: QrVersions.auto,
                  eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.indigo),
                ),
              ),
              const SizedBox(height: 15),
              SelectableText("Batch: $batch", style: const TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 10),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSupplyChainFlow(BuildContext context) {
    List<Widget> nodes = [];
    final logistics = _getSafeList(crop['logistics']);
    final wholesalers = _getSafeList(crop['wholesaler_data']);
    final retailers = _getSafeList(crop['retailer_data']);

    // 1. STAGE: FARM ORIGIN
    nodes.add(_buildFlowNode(
        title: "STAGE 1: FARM ORIGIN",
        subtitle: "${crop['farmer_name']} (${crop['farmer_group'] ?? 'N/A'})",
        detail: "⚖️ Harvest Qty: ${crop['quantity_kgs']} kg\n" // QUANTITY ADDED
                "👨‍🌾 Group: ${crop['farmer_group'] ?? 'No Group'}\n"
                "📍 Region: ${crop['From_Region_Area'] ?? 'Tamil Nadu'}\n"
                "🧬 Variety: ${crop['variety'] ?? 'Standard'}\n"
                "🌱 Breed: ${crop['breed'] ?? 'Native'}\n"
                "✨ Quality: ${crop['quality_status']}\n"
                "🕒 Recorded: ${_formatDateTime(crop['created_at'])}",
        icon: Icons.agriculture,
        color: Colors.green,
        isFirst: true,
        isLast: logistics.isEmpty && wholesalers.isEmpty && retailers.isEmpty));

    // 2. STAGE: TRANSIT - LOGISTICS
    for (int i = 0; i < logistics.length; i++) {
      var leg = logistics[i];
      nodes.add(_buildFlowNode(
          title: "STAGE 2: TRANSIT - LOGISTICS",
          subtitle: "Transport: ${leg['mode_of_transport']}",
          detail: "⚖️ Transport Qty: ${crop['quantity_kgs']} kg\n" // QUANTITY TRACKED
                  "🚛 From: ${leg['loaded_from']}\n"
                  "📍 Destination: ${leg['dispatch_destination']}\n"
                  "🏢 Received: ${leg['delivered_to'] ?? 'In-Transit'}\n"
                  "⏳ Time: ${leg['time_taken'] ?? 'Unknown'}\n"
                  "❄️ Storage: ${leg['storage_in_transport'] ?? 'Standard'}\n"
                  "🕒 Scan Time: ${_formatDateTime(leg['timestamp'])}",
          icon: Icons.local_shipping,
          color: Colors.blue,
          isFirst: false,
          isLast: wholesalers.isEmpty && retailers.isEmpty && i == logistics.length - 1));
    }

    // 3. STAGE: WHOLESALE HUB
    for (int i = 0; i < wholesalers.length; i++) {
      var ws = wholesalers[i];
      nodes.add(_buildFlowNode(
          title: "STAGE 3: WHOLESALE HUB",
          subtitle: "Warehouse: ${ws['delivered_to']}",
          detail: "⚖️ Qty Received: ${ws['quantity_received']} kg\n" // STAGE-SPECIFIC QTY
                  "📦 Packages: ${ws['packages']} Units\n"
                  "🏢 Warehouse ID: WS-${ws['id']}\n"
                  "🕒 Verification: ${_formatDateTime(ws['timestamp'])}",
          icon: Icons.warehouse,
          color: Colors.orange,
          isFirst: false,
          isLast: retailers.isEmpty && i == wholesalers.length - 1));
    }

    // 4. STAGE: RETAIL STOREFRONT
    for (int i = 0; i < retailers.length; i++) {
      var rt = retailers[i];
      nodes.add(_buildFlowNode(
          title: "STAGE 4: RETAIL STOREFRONT",
          subtitle: "Outlet ID: RT-${rt['id']}",
          detail: "⚖️ Stock Available: ${rt['quantity_available']} kg\n" // STAGE-SPECIFIC QTY
                  "💰 Sale Price: ₹${rt['selling_price']}/kg\n"
                  "✨ Grade: ${rt['quality']}\n"
                  "📉 Buy Price: ₹${rt['buy_price']}/kg\n"
                  "🕒 Last Update: ${_formatDateTime(rt['timestamp'])}",
          icon: Icons.storefront,
          color: Colors.purple,
          isFirst: false,
          isLast: i == retailers.length - 1));
    }

    return Column(children: nodes);
  }

  Widget _buildFlowNode({
    required String title,
    required String subtitle,
    required String detail,
    required IconData icon,
    required Color color,
    required bool isFirst,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))]),
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2.5,
                      color: color.withOpacity(0.2),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.withOpacity(0.15)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 5))]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: color, letterSpacing: 1.1)),
                        Icon(Icons.verified_user, size: 14, color: color.withOpacity(0.5)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(subtitle, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF1E293B))),
                    const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, thickness: 0.5)),
                    Text(detail, style: const TextStyle(color: Color(0xFF4A5568), fontSize: 12, height: 1.7, fontFamily: 'monospace', fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

