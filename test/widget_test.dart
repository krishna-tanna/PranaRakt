import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pranarakt/app.dart';
import 'package:pranarakt/core/constants/blood_constants.dart';
import 'package:pranarakt/features/auth/role_selection_screen.dart';
import 'package:pranarakt/services/app_state.dart';

void main() {
  testWidgets('PRANARAKT splash transitions to role selection and all 5 roles render',
      (WidgetTester tester) async {
    await tester.pumpWidget(const PranaRaktApp());
    expect(find.text('PRANARAKT'), findsOneWidget);

    // Advance past splash delay into onboarding
    await tester.pump(const Duration(milliseconds: 1700));
    await tester.pumpAndSettle();

    // Skip onboarding to role selection
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(RoleSelectionScreen), findsOneWidget);
    expect(find.text('Voluntary Donor'), findsOneWidget);
    expect(find.text('Patient / Requester'), findsOneWidget);
    expect(find.text('Hospital / Blood Bank'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Camp Organizer'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Camp Organizer'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Platform Admin'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Platform Admin'), findsOneWidget);

    // Scroll back up to Donor and test Instant Demo login -> DonorShell
    await tester.scrollUntilVisible(
      find.text('Voluntary Donor'),
      -250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Instant Demo').first);
    await tester.pumpAndSettle();
    expect(find.text('Find Requests'), findsOneWidget);
    expect(find.text('My Donations'), findsOneWidget);

    // Switch through Requester, Hospital, Camp Organizer, and Admin shells via Demo Role Switcher
    await tester.tap(find.byIcon(Icons.swap_horiz_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Patient / Requester'));
    await tester.pumpAndSettle();
    expect(find.text('Track Requests'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.swap_horiz_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hospital / Blood Bank'));
    await tester.pumpAndSettle();
    expect(find.text('Inventory'), findsOneWidget);
    expect(find.text('Screening'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.swap_horiz_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Camp Organizer'));
    await tester.pumpAndSettle();
    expect(find.text('Create Camp'), findsOneWidget);
    expect(find.text('Participants'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.swap_horiz_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Platform Admin'));
    await tester.pumpAndSettle();
    expect(find.text('Institutions'), findsOneWidget);
    expect(find.text('Reports'), findsOneWidget);
  });

  test('AppState matching, request creation, accept/decline, and safety rules work', () {
    final state = AppState();
    state.quickDemoSwitchRole(UserRole.requester);

    final req = state.createBloodRequest(
      patientReference: 'Ward 4 Test',
      bloodGroup: BloodGroup.oPos,
      component: BloodComponent.prbc,
      unitsRequired: 2,
      urgency: UrgencyLevel.critical,
      requiredBy: DateTime.now().add(const Duration(hours: 4)),
      hospitalName: 'Saurashtra Jeevan Blood Centre & Hospital',
      hospitalAddress: 'Civil Chowk',
      city: 'Rajkot',
      contactPhone: '+91 98000 20101',
      isSos: true,
    );

    expect(req.matches.isNotEmpty, true);
    expect(state.whatsAppMessages.any((m) => m.relatedRequestId == req.id), true);

    // Donor accepts willingness to be contacted
    state.respondToRequest(
      requestId: req.id,
      donorId: 'donor-1',
      accept: true,
      note: 'On my way',
    );
    final updated = state.requests.firstWhere((r) => r.id == req.id);
    expect(updated.acceptedCount, 1);

    // Screening safety check: cannot clear without compatibility check
    final blocked = state.updateScreeningStatus(
      donationId: 'DON-908',
      newStatus: ScreeningStatus.clearedForRelease,
      compatibilityChecked: false,
      labNotes: 'Test',
    );
    expect(blocked, false);

    // Inventory update & Camp registration & Admin verification
    state.quickDemoSwitchRole(UserRole.hospital);
    state.upsertInventory(
      institutionId: 'hosp-1',
      institutionName: 'Saurashtra Jeevan Blood Centre & Hospital',
      bloodGroup: BloodGroup.abPos,
      component: BloodComponent.plasma,
      unitsAvailable: 8,
      lowStockThreshold: 3,
    );
    expect(
      state.inventory.any((i) =>
          i.institutionId == 'hosp-1' &&
          i.bloodGroup == BloodGroup.abPos &&
          i.unitsAvailable == 8),
      true,
    );

    state.quickDemoSwitchRole(UserRole.admin);
    state.verifyInstitution('hosp-3', VerificationStatus.verified);
    final hosp3 = state.users.firstWhere((u) => u.id == 'hosp-3');
    expect(hosp3.institutionProfile?.verificationStatus, VerificationStatus.verified);
  });
}
