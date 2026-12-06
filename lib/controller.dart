import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilPengguna {
  const ProfilPengguna({
    required this.id,
    required this.nama,
    required this.catatan,
  });

  final String id;
  final String nama;
  final String catatan;
}

class Controller {
  Controller(FirebaseFirestore firestore)
    : _users = firestore.collection('profil_pengguna');

  final CollectionReference<Map<String, dynamic>> _users;

  /// Membaca seluruh dokumen profil dari Firestore secara real-time.
  /// Stream mengirim daftar baru setiap kali data di koleksi berubah.
  // ignore: non_constant_identifier_names
  Stream<List<ProfilPengguna>> StreamUsers() {
    return _users.snapshots().map(
      (snapshot) => snapshot.docs.map((doc) {
        final data = doc.data();
        return ProfilPengguna(
          id: doc.id,
          nama: data['nama'] as String? ?? '',
          catatan: data['catatan'] as String? ?? '',
        );
      }).toList(),
    );
  }

  /// Menyimpan nama dan catatan dari formulir sebagai dokumen baru.
  /// Firestore membuat ID dokumen dan mencatat waktu dari server.
  Future<void> createUsers({
    required String nama,
    required String catatan,
  }) async {
    await _users.add({
      'nama': nama.trim(),
      'catatan': catatan.trim(),
      'dibuatPada': FieldValue.serverTimestamp(),
    });
  }
}
