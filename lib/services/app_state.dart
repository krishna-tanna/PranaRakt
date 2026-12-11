import 'package:material_ui/material_ui.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/blood_constants.dart';
import '../core/utils/formatters.dart';
import '../data/mock_data.dart';
import '../models/admin_model.dart';
import '../models/camp_model.dart';
import '../models/inventory_model.dart';
import '../models/notification_model.dart';
import '../models/request_model.dart';
import '../models/screening_model.dart';
import '../models/user_model.dart';
import '../models/whatsapp_model.dart';
import 'auth_service.dart';
import 'matching_service.dart';
import 'whatsapp_service.dart';

class AppState extends ChangeNotifier {
  AppState({
    AuthService? authService,
    MatchingService? matchingService,
    WhatsAppService? whatsAppService,
  })  : _authService = authService ?? MockAuthService(),
        _matchingService = matchingService ?? MockMatchingService(),
        _whatsAppService = whatsAppService ?? MockWhatsAppService() {
    _users = MockData.initialUsers();
    _requests = MockData.initialRequests();
    _camps = MockData.initialCamps();
    _inventory = MockData.initialInventory();
    _inventoryHistory = MockData.initialInventoryHistory();
    _donations = MockData.initialDonations();
    _whatsAppMessages = MockData.initialWhatsAppMessages();
    _webhookLogs = MockData.initialWebhookLogs();
    _notifications = MockData.initialNotifications();
    _auditLogs = MockData.initialAuditLogs();
  }

  final AuthService _authService;
  final MatchingService _matchingService;
  final WhatsAppService _whatsAppService;

  late List<AppUser> _users;
  late List<BloodRequest> _requests;
  late List<BloodCamp> _camps;
  late List<InventoryRecord> _inventory;
  late List<InventoryHistoryEntry> _inventoryHistory;
  late List<DonationRecord> _donations;
  late List<WhatsAppMessage> _whatsAppMessages;
  late List<WebhookLog> _webhookLogs;
  late List<AppNotification> _notifications;
  late List<AuditLogEntry> _auditLogs;
  final List<String> _activityHistory = [
    'Session initialized in PRANARAKT Demo Mode',
  ];

  PlatformConfig _config = const PlatformConfig();
  AppUser? _currentUser;
  AppLanguage _language = AppLanguage.en;
  bool _isDarkMode = false;
  int _seq = 2000;

  // Getters
  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  AppLanguage get language => _language;
  bool get isDarkMode => _isDarkMode;
  PlatformConfig get config => _config;
  List<AppUser> get users => List.unmodifiable(_users);
  List<BloodRequest> get requests => List.unmodifiable(_requests);
  List<BloodCamp> get camps => List.unmodifiable(_camps);
  List<InventoryRecord> get inventory => List.unmodifiable(_inventory);
  List<InventoryHistoryEntry> get inventoryHistory =>
      List.unmodifiable(_inventoryHistory);
  List<DonationRecord> get donations => List.unmodifiable(_donations);
  List<WhatsAppMessage> get whatsAppMessages =>
      List.unmodifiable(_whatsAppMessages);
  List<WebhookLog> get webhookLogs => List.unmodifiable(_webhookLogs);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<AuditLogEntry> get auditLogs => List.unmodifiable(_auditLogs);
  List<String> get activityHistory => List.unmodifiable(_activityHistory);
  List<WhatsAppTemplate> get whatsAppTemplates =>
      MockData.whatsAppTemplates();

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  List<AppUser> get hospitals => _users
      .where((u) => u.role == UserRole.hospital && u.institutionProfile != null)
      .toList();

  List<AppUser> get verifiedHospitals => hospitals
      .where((u) =>
          u.institutionProfile!.verificationStatus ==
          VerificationStatus.verified)
      .toList();

  List<AppUser> get activeDonors => _users
      .where((u) =>
          u.role == UserRole.donor &&
          u.isActive &&
          !u.isSuspended &&
          (u.donorProfile?.isAvailable ?? false))
      .toList();

  String t(String key) => AppStrings.t(_language, key);

  String _nextId(String prefix) {
    _seq++;
    return '$prefix-$_seq';
  }

  // Theme & Language
  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    _logActivity('Switched theme to ${value ? "Dark" : "Light"} mode');
    notifyListeners();
  }

  void setLanguage(AppLanguage lang) {
    _language = lang;
    _logActivity('Changed display language to ${lang.displayName}');
    notifyListeners();
  }

  // Authentication & Demo Role Switching
  bool loginDemo({required String identifier, required UserRole role}) {
    final user = _authService.authenticateDemo(
      identifier: identifier,
      role: role,
      users: _users,
    );
    if (user == null) return false;
    _currentUser = user;
    _logActivity('Logged in as ${user.name} (${role.label})');
    notifyListeners();
    return true;
  }

  void quickDemoSwitchRole(UserRole role) {
    final user = _users.firstWhere(
      (u) => u.role == role && u.isActive && !u.isSuspended,
      orElse: () => _users.firstWhere((u) => u.role == role),
    );
    _currentUser = user;
    _logActivity('Demo switched to ${user.name} (${role.label})');
    notifyListeners();
  }

  AppUser registerDemoUser({
    required String name,
    required String email,
    required String phone,
    required UserRole role,
    required String city,
    required String area,
    BloodGroup? bloodGroup,
    DateTime? dateOfBirth,
    String? institutionName,
    String? institutionType,
    String? institutionAddress,
    String? licenseNumber,
    String? organizationName,
    OrganizerType? organizerType,
    String? organizerAddress,
  }) {
    final id = _nextId(role.shortLabel.toLowerCase());
    final newUser = AppUser(
      id: id,
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      role: role,
      city: city.trim(),
      area: area.trim(),
      isVerified: role == UserRole.donor ||
          role == UserRole.requester ||
          role == UserRole.admin,
      donorProfile: role == UserRole.donor
          ? DonorProfile(
              bloodGroup: bloodGroup ?? BloodGroup.oPos,
              dateOfBirth: dateOfBirth ?? DateTime(1998, 1, 1),
              isAvailable: true,
              approxLat: 22.30,
              approxLng: 70.80,
              totalDonations: 0,
            )
          : null,
      institutionProfile: role == UserRole.hospital
          ? InstitutionProfile(
              institutionName: institutionName ?? name.trim(),
              institutionType: institutionType ?? 'Hospital Blood Centre',
              address: institutionAddress ?? '$area, $city',
              licenseNumber: licenseNumber ?? 'GJ-SBTC-DEMO-NEW',
              verificationStatus: VerificationStatus.pending,
              approxLat: 22.30,
              approxLng: 70.80,
              distanceKm: 3.0,
            )
          : null,
      organizerProfile: role == UserRole.campOrganizer
          ? OrganizerProfile(
              organizationName: organizationName ?? name.trim(),
              organizerType: organizerType ?? OrganizerType.ngo,
              address: organizerAddress ?? '$area, $city',
              verificationStatus: VerificationStatus.pending,
            )
          : null,
    );

    _users = [newUser, ..._users];
    _currentUser = newUser;
    _addNotification(
      title: 'Welcome to PRANARAKT (${role.shortLabel})',
      body: role == UserRole.hospital || role == UserRole.campOrganizer
          ? 'Your demo account is registered and currently Pending Admin Verification.'
          : 'Your simulated account is active. You can explore all features safely.',
      category: NotificationCategory.system,
    );
    _logActivity('Registered new ${role.shortLabel} account: ${newUser.name}');
    notifyListeners();
    return newUser;
  }

  bool verifyOtp(String code) => _authService.verifySimulatedOtp(code);

  void logout() {
    if (_currentUser != null) {
      _logActivity('Logged out (${_currentUser!.name})');
    }
    _currentUser = null;
    notifyListeners();
  }

  void deactivateCurrentAccount() {
    final user = _currentUser;
    if (user == null) return;
    _updateUserInList(user.copyWith(isActive: false));
    _logAudit(
      actorName: user.name,
      actorRole: user.role.shortLabel,
      action: 'Deactivated own demo account',
      target: user.id,
    );
    _currentUser = null;
    notifyListeners();
  }

  // Profile, Consent, WhatsApp Preferences
  void updateCurrentProfile({
    required String name,
    required String phone,
    required String email,
    required String city,
    required String area,
    BloodGroup? bloodGroup,
    DateTime? lastDonationDate,
  }) {
    final user = _currentUser;
    if (user == null) return;
    final updated = user.copyWith(
      name: name,
      phone: phone,
      email: email,
      city: city,
      area: area,
      donorProfile: user.donorProfile?.copyWith(
        bloodGroup: bloodGroup,
        lastDonationDate: lastDonationDate,
      ),
    );
    _currentUser = updated;
    _updateUserInList(updated);
    _logActivity('Updated profile details');
    notifyListeners();
  }

  void updatePrivacyAndWhatsApp({
    bool? whatsappOptIn,
    bool? whatsappVerified,
    bool? contactConsent,
    bool? locationConsent,
  }) {
    final user = _currentUser;
    if (user == null) return;
    final updated = user.copyWith(
      whatsappOptIn: whatsappOptIn,
      whatsappVerified: whatsappVerified,
      contactConsent: contactConsent,
      locationConsent: locationConsent,
    );
    _currentUser = updated;
    _updateUserInList(updated);
    _logActivity('Updated consent & WhatsApp communication settings');
    notifyListeners();
  }

  void toggleDonorAvailability(bool available) {
    final user = _currentUser;
    if (user == null || user.donorProfile == null) return;
    final updated = user.copyWith(
      donorProfile: user.donorProfile!.copyWith(isAvailable: available),
    );
    _currentUser = updated;
    _updateUserInList(updated);
    _logActivity(
      'Donor availability set to ${available ? "Available" : "Unavailable"}',
    );
    notifyListeners();
  }

  void submitHealthQuestionnaire(HealthQuestionnaire q) {
    final user = _currentUser;
    if (user == null || user.donorProfile == null) return;
    final updated = user.copyWith(
      donorProfile: user.donorProfile!.copyWith(healthQuestionnaire: q),
    );
    _currentUser = updated;
    _updateUserInList(updated);
    _logActivity('Updated self-reported health questionnaire for professional review');
    notifyListeners();
  }

  // Emergency Request & Smart Donor Matching
  bool checkPotentialDuplicateRequest({
    required BloodGroup bloodGroup,
    required BloodComponent component,
    required String hospitalName,
  }) {
    return _matchingService.hasPotentialDuplicate(
      bloodGroup: bloodGroup,
      component: component,
      hospitalName: hospitalName,
      existingRequests: _requests,
    );
  }

  BloodRequest createBloodRequest({
    required String patientReference,
    required BloodGroup bloodGroup,
    required BloodComponent component,
    required int unitsRequired,
    required UrgencyLevel urgency,
    required DateTime requiredBy,
    required String hospitalName,
    required String hospitalAddress,
    required String city,
    required String contactPhone,
    String instructions = '',
    bool isSos = false,
  }) {
    final requester = _currentUser;
    final duplicate = checkPotentialDuplicateRequest(
      bloodGroup: bloodGroup,
      component: component,
      hospitalName: hospitalName,
    );

    final matches = _matchingService.findPotentiallyCompatibleDonors(
      recipientBloodGroup: bloodGroup,
      component: component,
      city: city,
      radiusKm: _config.defaultMatchingRadiusKm,
      allUsers: _users,
    );

    final reqId = _nextId('REQ');
    final now = DateTime.now();
    final newReq = BloodRequest(
      id: reqId,
      requesterId: requester?.id ?? 'req-1',
      requesterName: requester?.name ?? 'Demo Requester',
      patientReference: patientReference.trim(),
      bloodGroup: bloodGroup,
      component: component,
      unitsRequired: unitsRequired,
      urgency: urgency,
      requiredBy: requiredBy,
      hospitalName: hospitalName.trim(),
      hospitalAddress: hospitalAddress.trim(),
      city: city.trim(),
      contactPhone: contactPhone.trim(),
      status: matches.isEmpty
          ? RequestStatus.matching
          : RequestStatus.pendingResponse,
      createdAt: now,
      searchRadiusKm: _config.defaultMatchingRadiusKm,
      isSos: isSos,
      instructions: instructions.trim(),
      isDuplicateWarning: duplicate,
      matches: matches,
      timeline: [
        RequestTimelineEvent(
          title: isSos ? 'Emergency SOS Initiated' : 'Blood Request Created',
          subtitle:
              '$unitsRequired unit(s) ${bloodGroup.label} ${component.label} at $hospitalName',
          timestamp: now,
        ),
        RequestTimelineEvent(
          title: 'Smart Matching Completed',
          subtitle:
              '${matches.length} potentially compatible consenting donors found within ${_config.defaultMatchingRadiusKm.toStringAsFixed(0)} km',
          timestamp: now,
        ),
      ],
    );

    _requests = [newReq, ..._requests];

    // Generate simulated WhatsApp notifications for matched donors
    if (_config.whatsappAlertsEnabled) {
      for (final m in matches.take(_config.notificationBatchSize)) {
        final donor = _users.firstWhere((u) => u.id == m.donorId);
        final msg = _whatsAppService.buildEmergencyAlert(
          donor: donor,
          request: newReq,
          approxDistanceKm: m.approxDistanceKm,
        );
        _whatsAppMessages = [msg, ..._whatsAppMessages];
        _webhookLogs = [
          WebhookLog(
            id: _nextId('WH'),
            eventType: msg.status == WhatsAppDeliveryStatus.failed
                ? 'messages.status.failed'
                : 'messages.status.delivered',
            payloadSummary: '${msg.id} for $reqId (${msg.recipientPhoneMasked})',
            timestamp: now,
            success: msg.status != WhatsAppDeliveryStatus.failed,
          ),
          ..._webhookLogs,
        ];
      }
    }

    _addNotification(
      title:
          '${isSos ? "SOS " : ""}Request $reqId: ${bloodGroup.label} ${component.label}',
      body:
          'Notified ${matches.length} nearby consenting donors in $city (${_config.defaultMatchingRadiusKm.toStringAsFixed(0)} km radius).',
      category: NotificationCategory.emergency,
      isUrgent: urgency == UrgencyLevel.critical,
    );
    _logActivity('Created ${isSos ? "SOS " : ""}request $reqId (${bloodGroup.label})');
    notifyListeners();
    return newReq;
  }

  int expandRequestRadius(String requestId, double newRadiusKm) {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return 0;
    final req = _requests[idx];
    if (req.status.isTerminal) return 0;

    final existingIds = req.matches.map((m) => m.donorId).toSet();
    final additional = _matchingService.findPotentiallyCompatibleDonors(
      recipientBloodGroup: req.bloodGroup,
      component: req.component,
      city: req.city,
      radiusKm: newRadiusKm,
      allUsers: _users,
      alreadyContactedDonorIds: existingIds,
    );

    final updatedMatches = [...req.matches, ...additional];
    final updatedReq = req.copyWith(
      searchRadiusKm: newRadiusKm,
      matches: updatedMatches,
      status: updatedMatches.isNotEmpty
          ? RequestStatus.pendingResponse
          : req.status,
      timeline: [
        ...req.timeline,
        RequestTimelineEvent(
          title: 'Search Radius Expanded to ${newRadiusKm.toStringAsFixed(0)} km',
          subtitle: additional.isEmpty
              ? 'No additional consenting donors found in expanded radius'
              : '${additional.length} additional donor(s) matched & notified',
          timestamp: DateTime.now(),
        ),
      ],
    );

    _requests[idx] = updatedReq;

    for (final m in additional) {
      final donor = _users.firstWhere((u) => u.id == m.donorId);
      final msg = _whatsAppService.buildEmergencyAlert(
        donor: donor,
        request: updatedReq,
        approxDistanceKm: m.approxDistanceKm,
      );
      _whatsAppMessages = [msg, ..._whatsAppMessages];
    }

    _logActivity(
        'Expanded matching radius for $requestId to ${newRadiusKm.toStringAsFixed(0)} km (+${additional.length} donors)');
    notifyListeners();
    return additional.length;
  }

  void respondToRequest({
    required String requestId,
    required String donorId,
    required bool accept,
    String? note,
  }) {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = _requests[idx];
    final donor = _users.firstWhere(
      (u) => u.id == donorId,
      orElse: () => _users.first,
    );

    final existingIdx = req.matches.indexWhere((m) => m.donorId == donorId);
    final updatedMatches = [...req.matches];
    final now = DateTime.now();

    if (existingIdx != -1) {
      updatedMatches[existingIdx] = updatedMatches[existingIdx].copyWith(
        responseState:
            accept ? DonorResponseState.accepted : DonorResponseState.declined,
        deliveryStatus: WhatsAppDeliveryStatus.responded,
        contactConsentShared: accept && donor.contactConsent,
        responseNote: note?.trim().isEmpty ?? true ? null : note!.trim(),
        respondedAt: now,
      );
    } else {
      updatedMatches.add(
        DonorMatchResult(
          donorId: donor.id,
          donorDisplayAlias: 'Donor #${donor.id.toUpperCase()} (${donor.name})',
          bloodGroup: donor.donorProfile?.bloodGroup ?? req.bloodGroup,
          approxDistanceKm: 2.8,
          area: '${donor.area}, ${donor.city}',
          responseState: accept
              ? DonorResponseState.accepted
              : DonorResponseState.declined,
          deliveryStatus: WhatsAppDeliveryStatus.responded,
          contactConsentShared: accept && donor.contactConsent,
          maskedPhone: donor.phone,
          responseNote: note?.trim().isEmpty ?? true ? null : note!.trim(),
          respondedAt: now,
        ),
      );
    }

    final newStatus = accept &&
            (req.status == RequestStatus.pendingResponse ||
                req.status == RequestStatus.notificationsSent ||
                req.status == RequestStatus.matching)
        ? RequestStatus.coordinationInitiated
        : req.status;

    _requests[idx] = req.copyWith(
      status: newStatus,
      matches: updatedMatches,
      timeline: [
        ...req.timeline,
        RequestTimelineEvent(
          title: accept
              ? 'Donor Willing to Be Contacted'
              : 'Donor Declined Request',
          subtitle: accept
              ? '${donor.name} accepted contact coordination (medical screening still required)'
              : '${donor.name} declined at this time',
          timestamp: now,
        ),
      ],
    );

    _whatsAppMessages = [
      WhatsAppMessage(
        id: _nextId('WA'),
        recipientName: donor.name,
        recipientPhoneMasked: AppFormatters.maskPhone(donor.phone),
        recipientRoleLabel: 'Donor',
        category: WhatsAppMessageCategory.emergencyAlert,
        templateName: 'pranarakt_inbound_reply',
        body:
            '[SIMULATED] Inbound Donor Response for ${req.id}: ${accept ? "ACCEPT — Willing to be contacted" : "DECLINE"}${note != null && note.isNotEmpty ? " ($note)" : ""}',
        status: WhatsAppDeliveryStatus.responded,
        timestamp: now,
        relatedRequestId: req.id,
        simulatedResponse: accept ? 'ACCEPT' : 'DECLINE',
      ),
      ..._whatsAppMessages,
    ];

    _addNotification(
      title: accept
          ? 'Donor Responded: Willing to Contact (${req.id})'
          : 'Donor Response Logged (${req.id})',
      body: accept
          ? '${donor.name} confirmed willingness to be contacted for ${req.hospitalName}.'
          : '${donor.name} declined request ${req.id}.',
      category: NotificationCategory.emergency,
    );
    _logActivity(
        '${donor.name} ${accept ? "accepted contact for" : "declined"} ${req.id}');
    notifyListeners();
  }

  void updateRequestStatus(
    String requestId,
    RequestStatus newStatus, {
    String? actorNote,
  }) {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final req = _requests[idx];
    _requests[idx] = req.copyWith(
      status: newStatus,
      timeline: [
        ...req.timeline,
        RequestTimelineEvent(
          title: 'Status Updated: ${newStatus.label}',
          subtitle: actorNote ??
              (newStatus == RequestStatus.cancelled
                  ? 'Request cancelled; further notifications halted'
                  : 'Updated by ${_currentUser?.name ?? "Coordinator"}'),
          timestamp: DateTime.now(),
        ),
      ],
    );
    _logActivity('Request $requestId status changed to ${newStatus.label}');
    notifyListeners();
  }

  void flagRequestSuspicious(String requestId, bool suspicious) {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    _requests[idx] = _requests[idx].copyWith(isSuspicious: suspicious);
    _logAudit(
      actorName: _currentUser?.name ?? 'Admin',
      actorRole: _currentUser?.role.shortLabel ?? 'Admin',
      action: suspicious
          ? 'Flagged request as suspicious'
          : 'Cleared suspicious flag',
      target: requestId,
    );
    notifyListeners();
  }

  int expireOldRequestsSimulation() {
    int count = 0;
    final cutoff = DateTime.now().subtract(
      Duration(hours: _config.requestExpiryHours),
    );
    for (int i = 0; i < _requests.length; i++) {
      final r = _requests[i];
      if (!r.status.isTerminal && r.requiredBy.isBefore(cutoff)) {
        _requests[i] = r.copyWith(
          status: RequestStatus.expired,
          timeline: [
            ...r.timeline,
            RequestTimelineEvent(
              title: 'Auto-Expired',
              subtitle:
                  'Request exceeded ${_config.requestExpiryHours}h expiry window',
              timestamp: DateTime.now(),
            ),
          ],
        );
        count++;
      }
    }
    if (count > 0) notifyListeners();
    return count;
  }

  // Inventory Management (Hospital / Blood Bank)
  void upsertInventory({
    required String institutionId,
    required String institutionName,
    required BloodGroup bloodGroup,
    required BloodComponent component,
    required int unitsAvailable,
    required int lowStockThreshold,
    String reason = 'Institutional stock update (Demo)',
  }) {
    final idx = _inventory.indexWhere(
      (i) =>
          i.institutionId == institutionId &&
          i.bloodGroup == bloodGroup &&
          i.component == component,
    );
    final now = DateTime.now();
    int delta = unitsAvailable;
    if (idx != -1) {
      delta = unitsAvailable - _inventory[idx].unitsAvailable;
      _inventory[idx] = _inventory[idx].copyWith(
        unitsAvailable: unitsAvailable,
        lowStockThreshold: lowStockThreshold,
        lastUpdated: now,
      );
    } else {
      _inventory = [
        InventoryRecord(
          id: _nextId('INV'),
          institutionId: institutionId,
          institutionName: institutionName,
          bloodGroup: bloodGroup,
          component: component,
          unitsAvailable: unitsAvailable,
          lowStockThreshold: lowStockThreshold,
          lastUpdated: now,
        ),
        ..._inventory,
      ];
    }

    _inventoryHistory = [
      InventoryHistoryEntry(
        id: _nextId('IH'),
        institutionName: institutionName,
        bloodGroup: bloodGroup,
        component: component,
        deltaUnits: delta,
        reason: reason,
        timestamp: now,
      ),
      ..._inventoryHistory,
    ];

    if (unitsAvailable <= lowStockThreshold) {
      _addNotification(
        title: 'Low Stock Warning: ${bloodGroup.label} ${component.label}',
        body:
            '$institutionName has $unitsAvailable unit(s) (threshold: $lowStockThreshold).',
        category: NotificationCategory.system,
        isUrgent: true,
      );
    }
    _logActivity(
        'Updated inventory: ${bloodGroup.label} ${component.label} -> $unitsAvailable units');
    notifyListeners();
  }

  void deleteInventoryRecord(String id) {
    _inventory = _inventory.where((i) => i.id != id).toList();
    _logActivity('Removed inventory record $id');
    notifyListeners();
  }

  // Screening & Follow-Up (Hospital / Blood Bank + Donor)
  bool updateScreeningStatus({
    required String donationId,
    required ScreeningStatus newStatus,
    required bool compatibilityChecked,
    required String labNotes,
    String? followUpInstructions,
  }) {
    // Safety guard: cannot clear for release unless non-reactive & compatibility checked
    if (newStatus == ScreeningStatus.clearedForRelease && !compatibilityChecked) {
      return false;
    }

    final idx = _donations.indexWhere((d) => d.id == donationId);
    if (idx == -1) return false;
    final don = _donations[idx];
    final now = DateTime.now();
    final needsFollowUp = newStatus == ScreeningStatus.reactive ||
        newStatus == ScreeningStatus.furtherTestingRequired ||
        newStatus == ScreeningStatus.notSuitableForRelease;

    final updatedScreening = don.screening.copyWith(
      status: newStatus,
      medicalOfficerName: _currentUser?.name ?? don.screening.medicalOfficerName,
      compatibilityChecked: compatibilityChecked,
      updatedAt: now,
      labNotes: labNotes,
      followUpRequired: needsFollowUp,
      followUpInstructions: followUpInstructions ??
          (needsFollowUp
              ? 'Please contact ${don.institutionName} (${don.institutionPhone}) for confidential medical officer review and confirmatory testing.'
              : don.screening.followUpInstructions),
      urgentFollowUpSent: needsFollowUp ? true : don.screening.urgentFollowUpSent,
      auditTrail: [
        ...don.screening.auditTrail,
        ScreeningAuditEntry(
          actor: _currentUser?.name ?? 'Authorized Medical Officer',
          action: 'Updated screening status to ${newStatus.label}',
          timestamp: now,
        ),
      ],
    );

    _donations[idx] = don.copyWith(screening: updatedScreening);

    if (needsFollowUp) {
      final donor = _users.firstWhere(
        (u) => u.id == don.donorId,
        orElse: () => _users.first,
      );
      final safeWa = _whatsAppService.buildSafeFollowUpNotice(
        donor: donor,
        bloodCentreName: don.institutionName,
      );
      _whatsAppMessages = [safeWa, ..._whatsAppMessages];
      _addNotification(
        title: 'Confidential Follow-Up Notice (${don.id})',
        body:
            '${don.institutionName} posted a confidential update in your secure My Donations portal.',
        category: NotificationCategory.followUp,
        isUrgent: true,
      );
    }

    _logAudit(
      actorName: _currentUser?.name ?? 'Blood Centre Officer',
      actorRole: 'Hospital / Blood Bank',
      action: 'Screening updated to ${newStatus.label}',
      target: '${don.id} (${don.unitBagCode})',
    );
    notifyListeners();
    return true;
  }

  void acknowledgeFollowUp(String donationId) {
    final idx = _donations.indexWhere((d) => d.id == donationId);
    if (idx == -1) return;
    final don = _donations[idx];
    final now = DateTime.now();
    _donations[idx] = don.copyWith(
      screening: don.screening.copyWith(
        donorAcknowledgedFollowUp: true,
        auditTrail: [
          ...don.screening.auditTrail,
          ScreeningAuditEntry(
            actor: don.donorName,
            action: 'Donor acknowledged confidential follow-up instructions',
            timestamp: now,
          ),
        ],
      ),
    );
    _logActivity('Acknowledged follow-up instructions for $donationId');
    notifyListeners();
  }

  // Camps (Discovery, Organizer, Hospital Coordination, Admin Approval)
  BloodCamp createCamp({
    required String title,
    required String description,
    required String purpose,
    required DateTime date,
    required String startTime,
    required String endTime,
    required String venue,
    required String address,
    required String city,
    required String contactPhone,
    required int capacity,
    required DateTime registrationDeadline,
    required AppUser partnerBloodCentre,
  }) {
    final org = _currentUser;
    final isVerifiedOrg = org?.organizerProfile?.verificationStatus ==
        VerificationStatus.verified;
    final camp = BloodCamp(
      id: _nextId('CAMP'),
      title: title.trim(),
      description: description.trim(),
      purpose: purpose.trim(),
      organizerId: org?.id ?? 'org-1',
      organizerName:
          org?.organizerProfile?.organizationName ?? org?.name ?? 'Demo Organizer',
      organizerVerified: isVerifiedOrg,
      partnerBloodCentreId: partnerBloodCentre.id,
      partnerBloodCentreName:
          partnerBloodCentre.institutionProfile?.institutionName ??
              partnerBloodCentre.name,
      date: date,
      startTime: startTime,
      endTime: endTime,
      venue: venue.trim(),
      address: address.trim(),
      city: city.trim(),
      distanceKm: 4.1,
      contactPhone: contactPhone.trim(),
      capacity: capacity,
      registrationDeadline: registrationDeadline,
      status: CampStatus.pendingApproval,
    );
    _camps = [camp, ..._camps];
    _addNotification(
      title: 'Camp Submitted for Approval',
      body: '"${camp.title}" submitted with partner ${camp.partnerBloodCentreName}.',
      category: NotificationCategory.camp,
    );
    _logActivity('Submitted camp "${camp.title}" for Admin verification');
    notifyListeners();
    return camp;
  }

  void updateCampStatus(String campId, CampStatus newStatus, {String? note}) {
    final idx = _camps.indexWhere((c) => c.id == campId);
    if (idx == -1) return;
    final camp = _camps[idx];
    _camps[idx] = camp.copyWith(status: newStatus);

    // Notify registered donors via simulated WhatsApp on postponement or cancellation
    if (newStatus == CampStatus.postponed || newStatus == CampStatus.cancelled) {
      for (final reg in camp.registrations) {
        final donor = _users.firstWhere(
          (u) => u.id == reg.donorId,
          orElse: () => _users.first,
        );
        final msg = _whatsAppService.buildCampNotification(
          recipient: donor,
          camp: _camps[idx],
          eventSummary: newStatus == CampStatus.cancelled
              ? 'Camp Cancelled'
              : 'Camp Postponed',
        );
        _whatsAppMessages = [msg, ..._whatsAppMessages];
      }
    }

    _logAudit(
      actorName: _currentUser?.name ?? 'Coordinator',
      actorRole: _currentUser?.role.shortLabel ?? 'Role',
      action: 'Updated camp status to ${newStatus.label}',
      target: '${camp.title} ($campId)',
    );
    notifyListeners();
  }

  bool toggleCampRegistration(String campId) {
    final user = _currentUser;
    if (user == null) return false;
    final idx = _camps.indexWhere((c) => c.id == campId);
    if (idx == -1) return false;
    final camp = _camps[idx];
    final existing = camp.registrations.any((r) => r.donorId == user.id);

    List<CampRegistration> updatedRegs;
    if (existing) {
      updatedRegs =
          camp.registrations.where((r) => r.donorId != user.id).toList();
    } else {
      if (camp.registeredCount >= camp.capacity) return false;
      updatedRegs = [
        ...camp.registrations,
        CampRegistration(
          donorId: user.id,
          donorName: user.name,
          bloodGroup: user.donorProfile?.bloodGroup ?? BloodGroup.oPos,
          phoneMasked: AppFormatters.maskPhone(user.phone),
          registeredAt: DateTime.now(),
        ),
      ];
      final msg = _whatsAppService.buildCampNotification(
        recipient: user,
        camp: camp,
        eventSummary: 'Registration Confirmed',
      );
      _whatsAppMessages = [msg, ..._whatsAppMessages];
    }

    _camps[idx] = camp.copyWith(registrations: updatedRegs);
    _addNotification(
      title: existing
          ? 'Camp Registration Cancelled'
          : 'Camp Registration Confirmed',
      body: '${camp.title} (${AppFormatters.formatDate(camp.date)})',
      category: NotificationCategory.camp,
    );
    _logActivity(
        '${existing ? "Cancelled registration for" : "Registered for"} ${camp.title}');
    notifyListeners();
    return true;
  }

  void toggleParticipantAttendance(String campId, String donorId) {
    final idx = _camps.indexWhere((c) => c.id == campId);
    if (idx == -1) return;
    final camp = _camps[idx];
    final updated = camp.registrations
        .map((r) => r.donorId == donorId ? r.copyWith(attended: !r.attended) : r)
        .toList();
    _camps[idx] = camp.copyWith(registrations: updated);
    notifyListeners();
  }

  void sendCampAnnouncement(String campId, String messageText) {
    final idx = _camps.indexWhere((c) => c.id == campId);
    if (idx == -1) return;
    final camp = _camps[idx];
    for (final reg in camp.registrations) {
      final donor = _users.firstWhere(
        (u) => u.id == reg.donorId,
        orElse: () => _users.first,
      );
      _whatsAppMessages = [
        _whatsAppService.buildCampNotification(
          recipient: donor,
          camp: camp,
          eventSummary: messageText,
        ),
        ..._whatsAppMessages,
      ];
    }
    _addNotification(
      title: 'Camp Announcement Sent (${camp.registrations.length} donors)',
      body: '${camp.title}: $messageText',
      category: NotificationCategory.camp,
    );
    _logActivity('Sent camp announcement for ${camp.title}');
    notifyListeners();
  }

  void expressHospitalCampInterest(String campId) {
    final idx = _camps.indexWhere((c) => c.id == campId);
    if (idx == -1) return;
    _camps[idx] = _camps[idx].copyWith(hospitalPartnerInterest: true);
    _addNotification(
      title: 'Hospital Coordination Interest Logged',
      body:
          '${_currentUser?.institutionProfile?.institutionName ?? "Blood Centre"} expressed collection coordination interest for ${_camps[idx].title}.',
      category: NotificationCategory.camp,
    );
    notifyListeners();
  }

  // WhatsApp Centre Simulations
  void retryWhatsAppMessage(String messageId) {
    final idx = _whatsAppMessages.indexWhere((m) => m.id == messageId);
    if (idx == -1) return;
    final msg = _whatsAppMessages[idx];
    _whatsAppMessages[idx] = msg.copyWith(
      status: WhatsAppDeliveryStatus.delivered,
      timestamp: DateTime.now(),
      failureReason: null,
    );
    _webhookLogs = [
      WebhookLog(
        id: _nextId('WH'),
        eventType: 'messages.retry.delivered',
        payloadSummary: '${msg.id} delivered on simulated retry',
        timestamp: DateTime.now(),
        success: true,
      ),
      ..._webhookLogs,
    ];
    _logActivity('Retried simulated WhatsApp message ${msg.id}');
    notifyListeners();
  }

  void simulateWhatsAppReply({
    required String messageId,
    required bool accept,
  }) {
    final idx = _whatsAppMessages.indexWhere((m) => m.id == messageId);
    if (idx == -1) return;
    final msg = _whatsAppMessages[idx];
    _whatsAppMessages[idx] = msg.copyWith(
      status: WhatsAppDeliveryStatus.responded,
      simulatedResponse: accept
          ? 'ACCEPT — Willing to be contacted'
          : 'DECLINE — Unable to donate right now',
      timestamp: DateTime.now(),
    );
    _webhookLogs = [
      WebhookLog(
        id: _nextId('WH'),
        eventType: 'messages.inbound.button',
        payloadSummary:
            '${msg.id} simulated ${accept ? "ACCEPT" : "DECLINE"} webhook',
        timestamp: DateTime.now(),
        success: true,
      ),
      ..._webhookLogs,
    ];
    notifyListeners();
  }

  void sendCustomSimulatedWhatsApp({
    required WhatsAppMessageCategory category,
    required String recipientName,
    required String body,
  }) {
    final msg = WhatsAppMessage(
      id: _nextId('WA'),
      recipientName: recipientName,
      recipientPhoneMasked: '+91 98••••999',
      recipientRoleLabel: 'Demo Recipient',
      category: category,
      templateName: 'pranarakt_demo_preview_v1',
      body: '[SIMULATED] $body',
      status: WhatsAppDeliveryStatus.delivered,
      timestamp: DateTime.now(),
    );
    _whatsAppMessages = [msg, ..._whatsAppMessages];
    _logActivity('Dispatched simulated WhatsApp message ${msg.id}');
    notifyListeners();
  }

  // Admin Verification & Controls
  void verifyInstitution(String userId, VerificationStatus status, {String? remarks}) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx == -1) return;
    final user = _users[idx];
    if (user.institutionProfile == null) return;
    _users[idx] = user.copyWith(
      isVerified: status == VerificationStatus.verified,
      institutionProfile: user.institutionProfile!.copyWith(
        verificationStatus: status,
        adminRemarks: remarks,
      ),
    );
    _logAudit(
      actorName: _currentUser?.name ?? 'Admin',
      actorRole: 'Admin',
      action: 'Institution verification -> ${status.label}',
      target: user.institutionProfile!.institutionName,
    );
    notifyListeners();
  }

  void verifyOrganizer(String userId, VerificationStatus status, {String? remarks}) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx == -1) return;
    final user = _users[idx];
    if (user.organizerProfile == null) return;
    _users[idx] = user.copyWith(
      isVerified: status == VerificationStatus.verified,
      organizerProfile: user.organizerProfile!.copyWith(
        verificationStatus: status,
        adminRemarks: remarks,
      ),
    );
    _logAudit(
      actorName: _currentUser?.name ?? 'Admin',
      actorRole: 'Admin',
      action: 'Camp Organizer verification -> ${status.label}',
      target: user.organizerProfile!.organizationName,
    );
    notifyListeners();
  }

  void toggleUserSuspension(String userId) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx == -1) return;
    final u = _users[idx];
    _users[idx] = u.copyWith(isSuspended: !u.isSuspended);
    _logAudit(
      actorName: _currentUser?.name ?? 'Admin',
      actorRole: 'Admin',
      action: u.isSuspended ? 'Reinstated user' : 'Suspended user',
      target: '${u.name} (${u.id})',
    );
    notifyListeners();
  }

  void toggleUserFlag(String userId) {
    final idx = _users.indexWhere((u) => u.id == userId);
    if (idx == -1) return;
    final u = _users[idx];
    _users[idx] = u.copyWith(
      isFlagged: !u.isFlagged,
      flagReason: u.isFlagged ? null : 'Flagged by Admin for review',
    );
    notifyListeners();
  }

  void updatePlatformConfig(PlatformConfig newConfig) {
    _config = newConfig;
    _logAudit(
      actorName: _currentUser?.name ?? 'Admin',
      actorRole: 'Admin',
      action: 'Updated platform configuration',
      target:
          'Radius ${newConfig.defaultMatchingRadiusKm.toStringAsFixed(0)}km, Expiry ${newConfig.requestExpiryHours}h',
    );
    notifyListeners();
  }

  // Notifications
  void markNotificationRead(String id) {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  // Internal helpers
  void _updateUserInList(AppUser updated) {
    _users = _users.map((u) => u.id == updated.id ? updated : u).toList();
  }

  void _addNotification({
    required String title,
    required String body,
    required NotificationCategory category,
    bool isUrgent = false,
  }) {
    _notifications = [
      AppNotification(
        id: _nextId('NOTIF'),
        title: title,
        body: body,
        category: category,
        timestamp: DateTime.now(),
        isUrgent: isUrgent,
      ),
      ..._notifications,
    ];
  }

  void _logAudit({
    required String actorName,
    required String actorRole,
    required String action,
    required String target,
  }) {
    _auditLogs = [
      AuditLogEntry(
        id: _nextId('AUD'),
        actorName: actorName,
        actorRole: actorRole,
        action: action,
        target: target,
        timestamp: DateTime.now(),
      ),
      ..._auditLogs,
    ];
    _logActivity('$action ($target)');
  }

  void _logActivity(String entry) {
    _activityHistory.insert(
      0,
      '${AppFormatters.formatTime(DateTime.now())} — $entry',
    );
  }
}

class PranaScope extends InheritedNotifier<AppState> {
  const PranaScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PranaScope>();
    assert(scope != null, 'PranaScope not found in widget tree');
    return scope!.notifier!;
  }
}
