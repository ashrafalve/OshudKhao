import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_provider.dart';

// Built-in pharmacy data for Bangladesh (pre-bundled)
class PharmacyData {
  final int id;
  final String name;
  final String nameBn;
  final String division;
  final String district;
  final String address;
  final double latitude;
  final double longitude;
  final String phone;
  final bool isOpen24Hours;
  final String openTime;
  final String closeTime;

  const PharmacyData({
    required this.id,
    required this.name,
    required this.nameBn,
    required this.division,
    required this.district,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phone,
    this.isOpen24Hours = false,
    this.openTime = '08:00',
    this.closeTime = '22:00',
  });

  double distanceTo(Position pos) {
    return Geolocator.distanceBetween(
          pos.latitude,
          pos.longitude,
          latitude,
          longitude,
        ) /
        1000;
  }
}

// Pre-bundled pharmacy list for demo (major cities)
final List<PharmacyData> bundledPharmacies = [
  const PharmacyData(
    id: 1,
    name: 'Popular Pharmacy (Dhanmondi)',
    nameBn: 'পপুলার ফার্মেসি (ধানমন্ডি)',
    division: 'Dhaka',
    district: 'Dhaka',
    address: '27 Mirpur Road, Dhanmondi, Dhaka',
    latitude: 23.7461,
    longitude: 90.3742,
    phone: '01711-111111',
    isOpen24Hours: true,
  ),
  const PharmacyData(
    id: 2,
    name: 'Ibn Sina Pharmacy (Mirpur)',
    nameBn: 'ইবনে সিনা ফার্মেসি (মিরপুর)',
    division: 'Dhaka',
    district: 'Dhaka',
    address: 'Section 10, Mirpur, Dhaka',
    latitude: 23.8103,
    longitude: 90.3656,
    phone: '01911-222222',
    isOpen24Hours: false,
    openTime: '07:00',
    closeTime: '23:00',
  ),
  const PharmacyData(
    id: 3,
    name: 'Al-Madina Pharmacy (Gulshan)',
    nameBn: 'আল-মদিনা ফার্মেসি (গুলশান)',
    division: 'Dhaka',
    district: 'Dhaka',
    address: 'Gulshan 1, Dhaka',
    latitude: 23.7809,
    longitude: 90.4153,
    phone: '01811-333333',
    isOpen24Hours: true,
  ),
  const PharmacyData(
    id: 4,
    name: 'Square Pharmacy (Uttara)',
    nameBn: 'স্কোয়ার ফার্মেসি (উত্তরা)',
    division: 'Dhaka',
    district: 'Dhaka',
    address: 'Sector 3, Uttara, Dhaka',
    latitude: 23.8696,
    longitude: 90.3986,
    phone: '01711-444444',
    isOpen24Hours: false,
  ),
  const PharmacyData(
    id: 5,
    name: 'Noor Pharmacy (Motijheel)',
    nameBn: 'নূর ফার্মেসি (মতিঝিল)',
    division: 'Dhaka',
    district: 'Dhaka',
    address: 'Motijheel, Dhaka',
    latitude: 23.7232,
    longitude: 90.4165,
    phone: '01611-555555',
    isOpen24Hours: true,
  ),
  const PharmacyData(
    id: 6,
    name: 'City Pharmacy (Chittagong)',
    nameBn: 'সিটি ফার্মেসি (চট্টগ্রাম)',
    division: 'Chittagong',
    district: 'Chittagong',
    address: 'Agrabad, Chittagong',
    latitude: 22.3268,
    longitude: 91.8095,
    phone: '01711-666666',
    isOpen24Hours: false,
  ),
  const PharmacyData(
    id: 7,
    name: 'Green Pharmacy (Sylhet)',
    nameBn: 'গ্রিন ফার্মেসি (সিলেট)',
    division: 'Sylhet',
    district: 'Sylhet',
    address: 'Zindabazar, Sylhet',
    latitude: 24.8949,
    longitude: 91.8687,
    phone: '01811-777777',
    isOpen24Hours: false,
    openTime: '08:00',
    closeTime: '21:00',
  ),
  const PharmacyData(
    id: 8,
    name: 'Bismillah Pharmacy (Rajshahi)',
    nameBn: 'বিসমিল্লাহ ফার্মেসি (রাজশাহী)',
    division: 'Rajshahi',
    district: 'Rajshahi',
    address: 'Shaheb Bazar, Rajshahi',
    latitude: 24.3636,
    longitude: 88.6241,
    phone: '01911-888888',
    isOpen24Hours: false,
  ),
  const PharmacyData(
    id: 9,
    name: 'Medico Pharmacy (Khulna)',
    nameBn: 'মেডিকো ফার্মেসি (খুলনা)',
    division: 'Khulna',
    district: 'Khulna',
    address: 'KDA Avenue, Khulna',
    latitude: 22.8456,
    longitude: 89.5403,
    phone: '01711-999999',
    isOpen24Hours: true,
  ),
  const PharmacyData(
    id: 10,
    name: 'Life Care Pharmacy (Barisal)',
    nameBn: 'লাইফ কেয়ার ফার্মেসি (বরিশাল)',
    division: 'Barisal',
    district: 'Barisal',
    address: 'Band Road, Barisal',
    latitude: 22.7010,
    longitude: 90.3535,
    phone: '01811-000000',
    isOpen24Hours: false,
  ),
];

class PharmacyScreen extends StatefulWidget {
  const PharmacyScreen({super.key});

  @override
  State<PharmacyScreen> createState() => _PharmacyScreenState();
}

class _PharmacyScreenState extends State<PharmacyScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Position? _userPosition;
  bool _locationLoading = false;
  String _searchQuery = '';
  bool _showOpen24Only = false;
  List<PharmacyData> _filteredPharmacies = [];
  PharmacyData? _selectedPharmacy;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _filteredPharmacies = bundledPharmacies;
    _getUserLocation();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _getUserLocation() async {
    setState(() => _locationLoading = true);
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(seconds: 10),
      );
      setState(() {
        _userPosition = pos;
        _locationLoading = false;
        _applyFilters();
      });
    } catch (e) {
      setState(() => _locationLoading = false);
    }
  }

  void _applyFilters() {
    var filtered = bundledPharmacies.where((p) {
      if (_showOpen24Only && !p.isOpen24Hours) return false;
      if (_searchQuery.isNotEmpty &&
          !p.name.toLowerCase().contains(_searchQuery) &&
          !p.nameBn.contains(_searchQuery) &&
          !p.district.toLowerCase().contains(_searchQuery)) {
        return false;
      }
      return true;
    }).toList();

    if (_userPosition != null) {
      filtered.sort(
        (a, b) => a
            .distanceTo(_userPosition!)
            .compareTo(b.distanceTo(_userPosition!)),
      );
    }

    setState(() => _filteredPharmacies = filtered);
  }

  @override
  Widget build(BuildContext context) {
    final isBn = context.watch<AppProvider>().isBangla;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isBn ? 'ফার্মেসি খুঁজুন' : 'Find Pharmacy'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: [
            Tab(
              icon: const Icon(Icons.map_outlined),
              text: isBn ? 'ম্যাপ' : 'Map',
            ),
            Tab(
              icon: const Icon(Icons.list_outlined),
              text: isBn ? 'তালিকা' : 'List',
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Filters
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) {
                    _searchQuery = v.toLowerCase();
                    _applyFilters();
                  },
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: isBn
                        ? 'ফার্মেসি খুঁজুন...'
                        : 'Search pharmacies...',
                    hintStyle: const TextStyle(color: Colors.white60),
                    prefixIcon: const Icon(Icons.search, color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.15),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() => _showOpen24Only = !_showOpen24Only);
                        _applyFilters();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _showOpen24Only
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 14,
                              color: _showOpen24Only
                                  ? AppColors.primary
                                  : Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isBn ? '২৪ ঘন্টা' : '24 Hours',
                              style: TextStyle(
                                color: _showOpen24Only
                                    ? AppColors.primary
                                    : Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_locationLoading)
                      const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: _getUserLocation,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _userPosition != null
                                    ? Icons.location_on
                                    : Icons.location_off,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isBn ? 'আমার অবস্থান' : 'My Location',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const Spacer(),
                    Text(
                      '${_filteredPharmacies.length} ${isBn ? 'টি' : 'found'}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildMapView(isBn), _buildListView(isBn)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapView(bool isBn) {
    final center = _userPosition != null
        ? LatLng(_userPosition!.latitude, _userPosition!.longitude)
        : const LatLng(23.8103, 90.4125); // Dhaka center

    return FlutterMap(
      options: MapOptions(initialCenter: center, initialZoom: 12),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.oshudkhao',
          maxNativeZoom: 19,
          // Fallback tile for offline - tiles cached in device
        ),
        MarkerLayer(
          markers: [
            if (_userPosition != null)
              Marker(
                point: LatLng(
                  _userPosition!.latitude,
                  _userPosition!.longitude,
                ),
                width: 40,
                height: 40,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.info,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ..._filteredPharmacies.map(
              (p) => Marker(
                point: LatLng(p.latitude, p.longitude),
                width: 40,
                height: 40,
                child: GestureDetector(
                  onTap: () {
                    setState(() => _selectedPharmacy = p);
                    _showPharmacyDetail(p, isBn);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: p.isOpen24Hours
                          ? AppColors.success
                          : AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.local_pharmacy,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildListView(bool isBn) {
    if (_filteredPharmacies.isEmpty) {
      return Center(
        child: Text(
          isBn ? 'কোনো ফার্মেসি পাওয়া যায়নি' : 'No pharmacies found',
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _filteredPharmacies.length,
      itemBuilder: (context, i) {
        final p = _filteredPharmacies[i];
        final distance = _userPosition != null
            ? p.distanceTo(_userPosition!)
            : null;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: (p.isOpen24Hours ? AppColors.success : AppColors.primary)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.local_pharmacy,
                color: p.isOpen24Hours ? AppColors.success : AppColors.primary,
              ),
            ),
            title: Text(
              isBn ? p.nameBn : p.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2),
                Text(
                  p.address,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (p.isOpen24Hours)
                      _buildBadge(
                        isBn ? '২৪ ঘন্টা' : '24 Hours',
                        AppColors.success,
                      )
                    else
                      _buildBadge(
                        '${p.openTime} - ${p.closeTime}',
                        AppColors.info,
                      ),
                    if (distance != null) ...[
                      const SizedBox(width: 6),
                      _buildBadge(
                        '${distance.toStringAsFixed(1)} km',
                        AppColors.textSecondary,
                      ),
                    ],
                  ],
                ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.info_outline, color: AppColors.primary),
              onPressed: () => _showPharmacyDetail(p, isBn),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _showPharmacyDetail(PharmacyData p, bool isBn) {
    final distance = _userPosition != null
        ? p.distanceTo(_userPosition!)
        : null;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.local_pharmacy,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isBn ? p.nameBn : p.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      if (p.isOpen24Hours)
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 12,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isBn ? '২৪ ঘন্টা খোলা' : 'Open 24 Hours',
                              style: const TextStyle(
                                color: AppColors.success,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _detailRow(Icons.location_on_outlined, p.address),
            const SizedBox(height: 8),
            _detailRow(Icons.phone_outlined, p.phone),
            const SizedBox(height: 8),
            _detailRow(Icons.map_outlined, '${p.district}, ${p.division}'),
            if (distance != null) ...[
              const SizedBox(height: 8),
              _detailRow(
                Icons.directions_walk,
                '${distance.toStringAsFixed(2)} km ${isBn ? 'দূরে' : 'away'}',
              ),
            ],
            if (!p.isOpen24Hours) ...[
              const SizedBox(height: 8),
              _detailRow(Icons.schedule, '${p.openTime} - ${p.closeTime}'),
            ],
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
              label: Text(isBn ? 'বন্ধ করুন' : 'Close'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }
}
