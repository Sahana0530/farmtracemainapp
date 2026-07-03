import 'package:farm_trace/batch_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'farmer_form.dart';
import 'logistics_form.dart';
import 'wholesaler_form.dart';
import 'retailer_form.dart';
// import 'package:url_launcher/url_launcher.dart';

// --- HOME SCREEN ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
  }

  void _showSearchDialog(BuildContext context) {
  final TextEditingController batchController = TextEditingController();

  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: "Dismiss",
    barrierColor: Colors.black.withOpacity(0.4),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, anim1, anim2) => Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon and Title Section
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.location_on_rounded, 
                      color: Color(0xFF1B5E20), size: 32),
                ),
                const SizedBox(height: 16),
                const Text(
                  "Track Shipment",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Enter the Batch ID below to retrieve your \nshipment's current transit status.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.4),
                ),
                const SizedBox(height: 24),

                // Premium TextField
                TextField(
                  controller: batchController,
                  autofocus: true,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: "e.g., FT20260222-1",
                    prefixIcon: const Icon(Icons.qr_code_scanner, color: Color(0xFF1B5E20)),
                    filled: true,
                    fillColor: const Color(0xFFF5F5F5),
                    contentPadding: const EdgeInsets.symmetric(vertical: 18),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: Color(0xFF1B5E20), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Actions
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text("Cancel", 
                            style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1B5E20),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () {
                          if (batchController.text.isNotEmpty) {
                            Navigator.pop(context);
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => BatchDashboardScreen(
                                        highlightId: batchController.text)));
                          }
                        },
                        child: const Text("Track Journey",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, anim1, anim2, child) {
      return ScaleTransition(
        scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
        child: child,
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF2F5F9),
      drawer: _buildPremiumDrawer(context),
      body: CustomScrollView(
        slivers: [
          // --- FIXED & COMPACT APP BAR ---
          SliverAppBar(
            expandedHeight: 100.0, // Reduced height
            floating: true,
            pinned: true,
            elevation: 0,
            backgroundColor: const Color(0xFF1B5E20),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            leading: IconButton(
              icon:
                  const Icon(Icons.menu_rounded, color: Colors.white, size: 28),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            // 🔥 Title moved here to stay at the top aligned with menu icon
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 15,
                    backgroundColor: Colors.white,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/icon.png',
                        // 'cover' is the key to making it look perfectly rounded
                        fit: BoxFit.cover,
                        width: 40, // Match the diameter (radius * 2)
                        height: 40,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  "Farm Trace",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22, // Adjusted font size
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
            centerTitle: true,
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(24)),
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
                ),
              ),
            ),
          ),

          // 2. Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Row(
                children: [
                  Text(
                    "OPERATIONS MENU",
                    style: TextStyle(
                        color: Colors.grey[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        letterSpacing: 1.5),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8)),
                    child: Icon(Icons.grid_view_rounded,
                        size: 18, color: Colors.grey[500]),
                  )
                ],
              ),
            ),
          ),

          // 3. Premium Responsive Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                childAspectRatio: 0.9,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              delegate: SliverChildListDelegate([
                _buildPremiumGridCard(
                    context,
                    "Farmer\nEntry",
                    Icons.agriculture_rounded,
                    [const Color(0xFF66BB6A), const Color(0xFF2E7D32)],
                    () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const FarmerForm()))),
                _buildPremiumGridCard(
                    context,
                    "Logistics\nTransit",
                    Icons.local_shipping_rounded,
                    [const Color(0xFF4FC3F7), const Color(0xFF0277BD)],
                    () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const LogisticsForm()))),
                _buildPremiumGridCard(
                    context,
                    "Wholesale\nIntake",
                    Icons.warehouse_rounded,
                    [const Color(0xFFFFCA28), const Color(0xFFF57C00)],
                    () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const WholesalerForm()))),
                _buildPremiumGridCard(
                    context,
                    "Retail\nStock",
                    Icons.storefront_rounded,
                    [const Color(0xFFAB47BC), const Color(0xFF6A1B9A)],
                    () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const RetailerForm()))),

                // --- BATCH DASHBOARD ---
                _buildPremiumGridCard(
                    context,
                    "Batch\nDashboard",
                    Icons.dashboard_customize_rounded,
                    [const Color(0xFF5C6BC0), const Color(0xFF303F9F)],
                    () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const BatchDashboardScreen()))),

                // --- TRACK BATCH ---
                _buildPremiumGridCard(
                    context,
                    "Track\nBatch",
                    Icons.qr_code_scanner_rounded,
                    [const Color(0xFF26A69A), const Color(0xFF00695C)],
                    () => _showSearchDialog(context)),
              ]),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 50)),
        ],
      ),
    );
  }

  Widget _buildPremiumGridCard(BuildContext context, String title,
      IconData icon, List<Color> gradientColors, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
              color: gradientColors.last.withOpacity(0.5),
              blurRadius: 12,
              offset: const Offset(0, 8)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          splashColor: Colors.white24,
          child: Padding(
            padding:
                const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: Colors.white.withOpacity(0.2), width: 1),
                  ),
                  child: Icon(icon, size: 38, color: Colors.white),
                ),
                const Spacer(),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 19,
                    height: 1.1,
                    letterSpacing: 0.5,
                    shadows: [
                      Shadow(
                          color: Colors.black12,
                          blurRadius: 2,
                          offset: Offset(0, 1))
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.4),
                        borderRadius: BorderRadius.circular(2))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          // 1. Large Header with Logo
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 30, bottom: 30),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)]),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 15,
                    backgroundColor: Colors.white,
                    child: ClipOval(
                      child: Image.asset(
                        'assets/icon.png',
                        // 'cover' is the key to making it look perfectly rounded
                        fit: BoxFit.cover,
                        width: 40, // Match the diameter (radius * 2)
                        height: 40,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text("Farm Trace",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5)),
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20)),
                  child: const Text("Premium Version 1.0",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),

          // 2. Help & Support Details
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 10),
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  child: Text("CONTACT & SUPPORT",
                      style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2)),
                ),
                _buildContactTile(
                    Icons.phone_in_talk, "+91 98765 43210", "24/7 Helpline"),
                _buildContactTile(Icons.email_outlined, "support@farmtrace.com",
                    "Email Support"),
                _buildContactTile(
                    Icons.language, "www.farmtrace.com", "Visit Website"),
                // const Divider(height: 40, thickness: 1),
                // ListTile(
                //   contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                //   leading: Container(
                //     padding: const EdgeInsets.all(8),
                //     decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(10)),
                //     child: const Icon(Icons.logout, color: Colors.redAccent, size: 22),
                //   ),
                //   title: const Text("Log Out", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600, fontSize: 15)),
                //   onTap: () {},
                // ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
                child: Text("© 2026 Farm Trace Systems",
                    style: TextStyle(color: Colors.grey[400], fontSize: 12))),
          ),
        ],
      ),
    );
  }

  Widget _buildContactTile(IconData icon, String title, String subtitle) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: Colors.green[50], borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: const Color(0xFF1B5E20), size: 24),
      ),
      title: Text(title,
          style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF2D3748))),
      subtitle: Text(subtitle,
          style: TextStyle(color: Colors.grey[600], fontSize: 13)),
      trailing:
          Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
      onTap: () {},
    );
  }
}
