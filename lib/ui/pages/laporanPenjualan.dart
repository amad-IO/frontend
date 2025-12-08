import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../data/services/laporan_service.dart';
import '../../data/models/laporan_harian.dart';
import '../widgets/search_field.dart';
import '../widgets/laporan_card.dart';
import '../../core/role_helper.dart';

class LaporanPenjualanPage extends StatefulWidget {
  const LaporanPenjualanPage({super.key});

  @override
  State<LaporanPenjualanPage> createState() => _LaporanPenjualanPageState();
}

class _LaporanPenjualanPageState extends State<LaporanPenjualanPage> {
  final LaporanService _service = LaporanService();

  List<DailyReport> _allReports = [];
  List<DailyReport> _reports = [];

  bool _isLoading = false;
  String? _error;

  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  // Role validation saat page dibuka
  Future<void> _checkAccess() async {
    final isAdmin = await RoleHelper.isAdmin();
    if (!isAdmin && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Akses ditolak. Halaman ini khusus untuk Admin.'),
          backgroundColor: Colors.red,
        ),
      );
      Navigator.of(context).pop();
      return;
    }
    _fetchLaporan();
  }

  Future<void> _fetchLaporan() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await _service.fetchLaporan();
      setState(() {
        _allReports = data;
        _reports = data;
      });

      if (_query.isNotEmpty) _applyFilter(_query);

    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ==============================================================
  // FILTER TANPA MERUBAH UI
  // ==============================================================
  void _applyFilter(String q) {
    _query = q.trim().toLowerCase();
    
    print('Searching for: "$_query"');
    print('Total reports before filter: ${_allReports.length}');

    if (_query.isEmpty) {
      setState(() => _reports = List.from(_allReports));
      return;
    }

    setState(() {
      _reports = _allReports.map((day) {
        // Filter transaksi yang match
        final filteredTransaksi = day.transaksi.where((trx) {
          // cocok tanggal
          final matchTanggal = day.tanggal.toLowerCase().contains(_query);
          
          // Cek nama toko
          final matchToko = trx.namaToko.toLowerCase().contains(_query);
          
          // Cek nama kasir
          final matchKasir = trx.namaKasir.toLowerCase().contains(_query);
          
          // Cek nama produk
          final matchProduk = trx.produkTerjual.any(
            (p) => p.namaProduk.toLowerCase().contains(_query)
          );

          return matchTanggal || matchToko || matchKasir || matchProduk;
        }).toList();

        // Return day dengan transaksi yang sudah difilter
        return DailyReport(
          tanggal: day.tanggal,
          totalHarian: day.totalHarian,
          transaksi: filteredTransaksi,
        );
      }).where((day) => day.transaksi.isNotEmpty).toList(); // Hanya tampilkan hari yang punya transaksi
      
      print('Reports after filter: ${_reports.length}');
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppTheme.primaryCream,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(180),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(50)),
          child: Container(
            decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
            child: SafeArea(
              child: Column(
                children: [
                  SizedBox(
                    height: 80,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 8,
                          top: 8,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                                color: AppTheme.primaryCream),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Text(
                            'Laporan Penjualan',
                            style: GoogleFonts.poppins(
                              color: AppTheme.primaryCream,
                              fontSize: 25,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 15),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 260),
                    child: SearchField(
                      hintText: 'Cari',
                      controller: _search,
                      onChanged: _applyFilter,
                      onClear: () => _applyFilter(''),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
        child: Text("Gagal memuat laporan:\n$_error",
            textAlign: TextAlign.center,
            style: t.bodyMedium?.copyWith(color: Colors.red)),
      )
          : _reports.isEmpty
          ? Center(
        child: Text(
          _query.isEmpty
              ? 'Tidak ada laporan penjualan'
              : 'Laporan tidak ditemukan',
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: AppTheme.textSubtle,
          ),
        ),
      )
          : RefreshIndicator(
        onRefresh: _fetchLaporan,
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 30),
          itemCount: _reports.length,
          itemBuilder: (context, i) {
            final day = _reports[i];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- HEADER TANGGAL ---
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      day.tanggal,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      "Rp${day.totalHarian.toInt()}",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // --- LIST TRANSAKSI ---
                ...day.transaksi.map((trx) {
                  return LaporanCard(transaksi: trx);
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}
