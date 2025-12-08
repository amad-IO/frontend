import 'package:flutter/foundation.dart';
import '../data/models/toko.dart';
import '../data/services/toko_service.dart';

class TokoController extends ChangeNotifier {
  Toko? item;
  bool loading = false;

  final TokoService service;
  TokoController.http() : service = TokoService();

  // ============================================================
  // TAMBAH TOKO TANPA KASIR ID (siapapun bisa nambah toko)
  // ============================================================
  Future<void> tambahToko({
    required String namaToko,
    required String alamat,
    required int kasirId,
  }) async {
    loading = true;
    notifyListeners();

    final tokoBaru = await service.tambahToko({
      "namaToko": namaToko,
      "alamat": alamat,
      "kasirId": kasirId
    });

    if (tokoBaru != null) item = tokoBaru;

    loading = false;
    notifyListeners();
  }



  // ============================================================
  // UPDATE TOKO
  // ============================================================
  Future<void> updateToko({
    required int tokoId,
    required String namaToko,
    required String alamat,
    required int kasirId,
  }) async {
    loading = true;
    notifyListeners();

    final data = {
      "namaToko": namaToko,
      "alamat": alamat,
      "kasirId": kasirId,   // 👈 BACKEND WAJIB INI
    };

    final tokoUpdated = await service.updateToko(tokoId, data);

    if (tokoUpdated != null) item = tokoUpdated;

    loading = false;
    notifyListeners();
  }





  // ============================================================
  void clear() {
    item = null;
    notifyListeners();
  }
}
