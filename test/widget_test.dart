import 'dart:async';

import 'package:direktori_pengguna/controller.dart';
import 'package:direktori_pengguna/users_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Validasi nama dan tampilkan profil dari stream setelah disimpan',
    (tester) async {
      final controller = _TestController();
      addTearDown(controller.profiles.close);
      await tester.pumpWidget(
        MaterialApp(home: UsersPage(controller: controller, isEmulator: true)),
      );
      controller.profiles.add([]);
      await tester.pumpAndSettle();
      expect(find.text('Belum ada pengguna'), findsOneWidget);

      await tester.tap(find.text('Tambah pengguna'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(find.text('Nama wajib diisi.'), findsOneWidget);
      expect(controller.saved, isNull);

      await tester.enterText(find.byType(TextField).first, '  Rani  ');
      await tester.enterText(find.byType(TextField).last, 'Profil demo');
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(controller.saved?.nama, 'Rani');
      expect(find.text('1 pengguna tersimpan'), findsOneWidget);
      expect(find.text('Rani'), findsOneWidget);
      expect(find.text('Profil demo'), findsOneWidget);
    },
  );
}

class _TestController implements Controller {
  final profiles = StreamController<List<ProfilPengguna>>();
  ProfilPengguna? saved;

  @override
  // ignore: non_constant_identifier_names
  Stream<List<ProfilPengguna>> StreamUsers() => profiles.stream;

  @override
  Future<void> createUsers({
    required String nama,
    required String catatan,
  }) async {
    final user = ProfilPengguna(id: 'profil-1', nama: nama, catatan: catatan);
    saved = user;
    profiles.add([user]);
  }
}
