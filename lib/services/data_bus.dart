import 'package:flutter/foundation.dart';

/// Memberi tahu layar-layar yang membuka data bahwa data berubah
/// (misalnya setelah tambah/ubah/hapus), supaya otomatis memuat ulang.
class DataBus extends ChangeNotifier {
  DataBus._();
  static final DataBus instance = DataBus._();

  void bump() => notifyListeners();
}
