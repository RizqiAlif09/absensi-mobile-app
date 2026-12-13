import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadir_tepat/main.dart';
import 'package:hadir_tepat/services/attendance_api.dart';

void main() {
  test('office radius includes GPS uncertainty in its boundary check', () {
    expect(
      isWithinOfficeRadius(distanceM: 60, accuracyM: 20, radiusM: 100),
      isTrue,
    );
    expect(
      isWithinOfficeRadius(distanceM: 90, accuracyM: 20, radiusM: 100),
      isFalse,
    );
  });

  testWidgets('login screen renders worker credentials fields', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          onSignIn: (_, __) async {},
          onSignUp: (_, __, ___) async {},
        ),
      ),
    );

    expect(find.text('ID pekerja'), findsOneWidget);
    expect(find.text('PIN'), findsOneWidget);
  });

  testWidgets('registration form only offers employee account fields',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: RegisterScreen(onRegister: (_, __, ___) async {}),
      ),
    );

    expect(find.text('Daftar akun'), findsOneWidget);
    expect(
      find.textContaining('hanya untuk karyawan yang sudah terdaftar'),
      findsOneWidget,
    );
    expect(find.byType(TextFormField), findsNWidgets(4));
    expect(find.text('Peran'), findsNothing);
  });

  testWidgets('registration rejects mismatched PIN confirmation',
      (tester) async {
    var submitted = false;
    await tester.pumpWidget(
      MaterialApp(
        home: RegisterScreen(
          onRegister: (_, __, ___) async {
            submitted = true;
          },
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Rani Putri');
    await tester.enterText(find.byType(TextFormField).at(1), 'EMP-00128');
    await tester.enterText(find.byType(TextFormField).at(2), '1234');
    await tester.enterText(find.byType(TextFormField).at(3), '4321');
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daftar akun'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi PIN belum cocok.'), findsOneWidget);
    expect(submitted, isFalse);
  });

  test('history month navigation handles year boundaries', () {
    expect(shiftAttendanceMonth('2026-01', -1), '2025-12');
    expect(shiftAttendanceMonth('2026-12', 1), '2027-01');
  });

  testWidgets('history month controls request data and open attendance details',
      (tester) async {
    String? requestedMonth;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HistoryScreen(
            data: {
              'items': [
                {
                  'id': 'attendance-1',
                  'workDate': '2026-06-02',
                  'checkInAt': '2026-06-02T01:00:00.000Z',
                  'checkOutAt': '2026-06-02T09:00:00.000Z',
                  'lateMinutes': 10,
                  'overtimeMinutes': 30,
                  'inStatus': 'late',
                  'outStatus': 'overtime',
                },
              ],
            },
            month: '2026-06',
            latestMonth: '2026-06',
            isLoading: false,
            error: null,
            onChangeMonth: (month) async => requestedMonth = month,
            onRefresh: () async {},
            onRequestCorrection: (_) {},
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Bulan sebelumnya'));
    await tester.pumpAndSettle();
    expect(requestedMonth, '2026-05');
    expect(
      tester.widget<IconButton>(find.byType(IconButton).last).onPressed,
      isNull,
    );

    await tester.ensureVisible(find.byType(AttendanceRecordTile));
    await tester.tap(find.byType(AttendanceRecordTile));
    await tester.pumpAndSettle();
    expect(find.text('Detail kehadiran'), findsOneWidget);
    expect(find.text('Keterlambatan'), findsOneWidget);
    expect(find.text('Ajukan koreksi ke HR'), findsOneWidget);
  });

  testWidgets('employee profile opens current account and office details',
      (tester) async {
    final api = AttendanceApi();
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfileScreen(
            api: api,
            user: {
              'name': 'Rani Putri',
              'employeeCode': 'EMP-00128',
              'jobTitle': 'Operator',
              'role': 'worker',
              'location': {'id': 'loc-1'},
            },
            today: {
              'location': {'name': 'Kantor Pusat', 'radiusM': 100},
            },
            corrections: const [],
            isDark: false,
            onToggleTheme: () {},
            onSignOut: () async {},
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Detail akun karyawan'));
    await tester.tap(find.text('Detail akun karyawan'));
    await tester.pumpAndSettle();

    expect(find.text('Rani Putri'), findsOneWidget);
    expect(find.text('EMP-00128'), findsOneWidget);
    expect(find.text('Operator'), findsOneWidget);
    expect(find.text('Kantor Pusat'), findsOneWidget);
    expect(find.text('100 meter'), findsOneWidget);
    expect(find.text('Salin ID karyawan'), findsOneWidget);
  });

  testWidgets('rejected emulator attendance is not shown as successful',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ResultScreen(
          response: {
            'status': 'rejected_mock_location',
            'verificationMode': 'mock',
            'serverTime': '2026-12-01T10:00:00.000Z',
            'event': {
              'eventType': 'check_in',
              'result': 'rejected_mock_location'
            },
          },
        ),
      ),
    );

    expect(find.text('Absensi tidak tercatat'), findsOneWidget);
    expect(find.text('Lokasi emulator/simulasi ditolak'), findsOneWidget);
    expect(
      find.text('Absensi ditolak server dan tidak masuk ke riwayat kehadiran.'),
      findsOneWidget,
    );
  });

  testWidgets('unavailable production verification explains rejection',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ResultScreen(
          response: {
            'status': 'rejected_verification_unavailable',
            'verificationMode': 'unavailable',
            'serverTime': '2026-12-13T10:00:00.000Z',
            'event': {
              'eventType': 'check_in',
              'result': 'rejected_verification_unavailable'
            },
          },
        ),
      ),
    );

    expect(find.text('Absensi tidak tercatat'), findsOneWidget);
    expect(
      find.text('Verifikasi absensi belum tersedia di server'),
      findsOneWidget,
    );
    expect(find.text('Kehadiran berhasil dicatat oleh server.'), findsNothing);
  });

  testWidgets('notification page reflects current attendance state',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: NotificationsScreen(
          today: {
            'workDate': '2026-12-01',
            'attendance': {'checkInAt': '2026-12-01T01:00:00.000Z'},
          },
          corrections: const [],
        ),
      ),
    );

    expect(find.text('Jangan lupa absen keluar'), findsOneWidget);
    expect(find.text('Pantau pengajuan koreksi'), findsOneWidget);
    expect(find.textContaining('Notifikasi push belum diaktifkan'),
        findsOneWidget);
  });

  testWidgets('change PIN screen validates confirmation before submission',
      (tester) async {
    final api = AttendanceApi();
    addTearDown(api.close);

    await tester.pumpWidget(
      MaterialApp(home: ChangePinScreen(api: api)),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'old-pin');
    await tester.enterText(find.byType(TextFormField).at(1), '1234');
    await tester.enterText(find.byType(TextFormField).at(2), '4321');
    await tester.ensureVisible(find.text('Simpan PIN baru'));
    await tester.tap(find.text('Simpan PIN baru'));
    await tester.pumpAndSettle();

    expect(find.text('Konfirmasi PIN belum cocok.'), findsOneWidget);
  });
}
