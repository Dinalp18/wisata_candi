import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi/data/candi_data.dart';
import 'package:wisata_candi/data/user_session.dart';
import 'package:wisata_candi/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    for (final candi in candiList) {
      candi.isFavorite = false;
    }
    UserSession.instance.signOut();
  });

  testWidgets('Navigasi tab utama, detail, favorit, pencarian, dan autentikasi',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Home screen tampil dengan daftar candi
    expect(find.text('Wisata Candi'), findsOneWidget);
    expect(find.text('Candi Borobudur'), findsWidgets);

    // Buka DetailScreen dari HomeScreen dan tandai sebagai favorit
    await tester.tap(find.text('Candi Borobudur').first);
    await tester.pumpAndSettle();

    expect(find.text('Deskripsi'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsWidgets);

    // Kembali ke HomeScreen
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    // Pindah ke tab Favorite dan pastikan Candi Borobudur muncul
    await tester.tap(find.text('Favorite'));
    await tester.pumpAndSettle();
    expect(find.text('Candi Favorit'), findsOneWidget);
    expect(find.text('Candi Borobudur'), findsWidgets);

    // Pindah ke tab Search dan filter candi
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Pencarian Candi'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Prambanan');
    await tester.pumpAndSettle();
    expect(find.text('Candi Prambanan'), findsOneWidget);

    // Pindah ke tab Profile, buka Sign In, lalu daftar dan masuk
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'user');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.text(': user'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Sign Out'), findsOneWidget);

    // Cek tombol kamera pada foto profil membuka pilihan Galeri dan Kamera
    await tester.tap(find.byIcon(Icons.camera_alt));
    await tester.pumpAndSettle();
    expect(find.text('Galeri'), findsOneWidget);
    expect(find.text('Kamera'), findsOneWidget);
  });
}
