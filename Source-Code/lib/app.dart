import 'package:material_ui/material_ui.dart';
import 'core/constants/app_colors.dart';
import 'core/localization/app_language.dart';
import 'core/localization/app_strings.dart';
import 'core/services/local_notification_service.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/scheme_search_engine.dart';
import 'data/database/savevia_database.dart';
import 'data/models/app_notification.dart';
import 'data/models/citizen_user.dart';
import 'data/models/gov_service.dart';
import 'data/models/notification_settings.dart';
import 'data/repositories/gov_service_repository.dart';
import 'data/repositories/notification_storage.dart';
import 'presentation/screens/applications_screen.dart';
import 'presentation/screens/application_guidance_screen.dart';
import 'presentation/screens/auth/forgot_password_screen.dart';
import 'presentation/screens/auth/guest_login_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/registration_screen.dart';
import 'presentation/screens/document_checklist_screen.dart';
import 'presentation/screens/eligibility_checker_screen.dart';
import 'presentation/screens/help_faq_screen.dart';
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/notifications_screen.dart';
import 'presentation/screens/onboarding_screen.dart';
import 'presentation/screens/privacy_policy_screen.dart';
import 'presentation/screens/profile_screen.dart';
import 'presentation/screens/saved_schemes_screen.dart';
import 'presentation/screens/scheme_comparison_screen.dart';
import 'presentation/screens/scheme_detail_screen.dart';
import 'presentation/screens/services_screen.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/widgets/edit_profile_sheet.dart';

/// Root Savevia application managing bilingual state, theme mode, and navigation.
class SaveviaApp extends StatefulWidget {
  SaveviaApp({
    super.key,
    this.splashDuration = const Duration(milliseconds: 2400),
    SaveviaDatabase? database,
    this.notificationStorage = const NotificationStorage(),
    this.enableNativeNotifications = true,
  }) : database = database ?? SaveviaDatabase();

  final Duration splashDuration;
  final SaveviaDatabase database;
  final NotificationStorage notificationStorage;
  final bool enableNativeNotifications;

  @override
  State<SaveviaApp> createState() => _SaveviaAppState();
}

enum _AuthView { login, register, forgotPassword, guest }

class _SaveviaAppState extends State<SaveviaApp> {
  final TextEditingController _searchController = TextEditingController();

  AppLanguage _language = AppLanguage.english;
  ThemeMode _themeMode = ThemeMode.light;
  bool _showSplash = true;
  bool _showOnboarding = true;
  CitizenUser? _currentUser;
  _AuthView _authView = _AuthView.login;
  int _selectedIndex = 0;
  ServiceCategory? _selectedCategory;
  bool _showBookmarkedOnly = false;
  String _searchQuery = '';
  Set<String> _bookmarkedIds = {'srv_community_cert', 'srv_patta_chitta'};
  Map<String, Set<int>> _checklistProgress = {};
  List<GovService> _schemes = GovServiceRepository.services;
  List<ServiceApplication> _applications = [
    ...GovServiceRepository.initialApplications,
  ];
  List<ActivityLogEntry> _activityHistory = [];
  List<AppNotification> _notifications = [
    ...NotificationSeed.items,
  ];
  NotificationSettings _notificationSettings = const NotificationSettings();
  late final LocalNotificationService _localNotifications =
      LocalNotificationService(enablePlugin: widget.enableNativeNotifications);

  String get _activeUserKey =>
      _currentUser?.contact ?? const CitizenUser.guest().contact;

  @override
  void initState() {
    super.initState();
    _loadPersistedState();
  }

  Future<void> _loadPersistedState() async {
    final langCode = await widget.database.getPreference('language');
    final darkPref = await widget.database.getPreference('dark_mode');
    final loadedSchemes = await widget.database.loadSchemes();
    final loadedNotifSettings =
        await widget.notificationStorage.loadSettings();
    final loadedNotifHistory =
        await widget.database.loadNotificationHistory();
    await _reloadUserScopedData(_activeUserKey);

    if (!mounted) return;
    setState(() {
      if (langCode == AppLanguage.tamil.code) {
        _language = AppLanguage.tamil;
      }
      if (darkPref == 'true') {
        _themeMode = ThemeMode.dark;
      }
      if (loadedSchemes.isNotEmpty) {
        _schemes = loadedSchemes;
      }
      _notificationSettings = loadedNotifSettings;
      _notifications = loadedNotifHistory;
    });
    _syncLocalNotifications();
  }

  Future<void> _reloadUserScopedData(String userKey) async {
    final loadedBookmarks = await widget.database.loadBookmarks(userKey);
    final loadedChecklist = await widget.database.loadChecklists(userKey);
    final loadedApps = await widget.database.loadApplications(userKey);
    final loadedHistory = await widget.database.loadActivityHistory(userKey);
    if (!mounted) return;
    setState(() {
      _bookmarkedIds = loadedBookmarks;
      _checklistProgress = loadedChecklist;
      _applications = loadedApps;
      _activityHistory = loadedHistory;
    });
  }

  Future<void> _recordActivity({
    required String eventType,
    required String titleEn,
    required String titleTa,
    required String detailEn,
    required String detailTa,
  }) async {
    await widget.database.logActivity(
      userContact: _activeUserKey,
      eventType: eventType,
      titleEn: titleEn,
      titleTa: titleTa,
      detailEn: detailEn,
      detailTa: detailTa,
    );
    final updated = await widget.database.loadActivityHistory(_activeUserKey);
    if (!mounted) return;
    setState(() => _activityHistory = updated);
  }

  void _syncLocalNotifications() {
    final savedServices =
        _schemes.where((s) => _bookmarkedIds.contains(s.id)).toList();
    _localNotifications.syncSchedules(
      settings: _notificationSettings,
      savedServices: savedServices,
      checklistProgress: _checklistProgress,
      applications: _applications,
      isTamil: _language == AppLanguage.tamil,
    );
  }

  void _advanceApplicationStatus(BuildContext scaffoldContext, String refId) {
    final strings = AppStrings(_language);
    setState(() {
      _applications = _applications.map((app) {
        if (app.referenceId != refId) return app;
        if (app.status == ApplicationStatus.submitted) {
          return app.copyWith(
            status: ApplicationStatus.inReview,
            progress: 0.65,
            updatedEn: 'Department verification in progress',
            updatedTa: 'துறை சார்ந்த சரிபார்ப்பு நடைபெறுகிறது',
          );
        }
        return app.copyWith(
          status: ApplicationStatus.approved,
          progress: 1.0,
          updatedEn: 'Approved & verified • Ready to download',
          updatedTa: 'அங்கீகரிக்கப்பட்டது • பதிவிறக்கத் தயார்',
        );
      }).toList();
    });
    widget.database.saveApplications(_activeUserKey, _applications);
    _recordActivity(
      eventType: 'application_updated',
      titleEn: 'Application Progress Updated',
      titleTa: 'விண்ணப்ப நிலை புதுப்பிக்கப்பட்டது',
      detailEn: 'Updated tracking status for $refId',
      detailTa: '$refId விண்ணப்ப நிலை புதுப்பிக்கப்பட்டது',
    );
    _showBanner(scaffoldContext, strings.applicationUpdatedMsg);
  }

  void _toggleDocumentChecklist(String serviceId, int docIndex) {
    setState(() {
      final current = _checklistProgress.putIfAbsent(serviceId, () => <int>{});
      if (!current.add(docIndex)) {
        current.remove(docIndex);
      }
    });
    widget.database.saveChecklists(_activeUserKey, _checklistProgress);
    _recordActivity(
      eventType: 'checklist_updated',
      titleEn: 'Checklist Updated',
      titleTa: 'ஆவணப் பட்டியல் புதுப்பிக்கப்பட்டது',
      detailEn: 'Updated required document item for $serviceId',
      detailTa: '$serviceId ஆவணப் பட்டியல் சேமிக்கப்பட்டது',
    );
  }

  void _resetSchemeChecklist(String serviceId) {
    setState(() {
      _checklistProgress.remove(serviceId);
    });
    widget.database.saveChecklists(_activeUserKey, _checklistProgress);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<GovService> get _filteredServices {
    final results = SchemeSearchEngine.search(
      services: _schemes,
      query: _searchQuery,
      category: _selectedCategory,
    );
    if (!_showBookmarkedOnly) return results;
    return results.where((s) => _bookmarkedIds.contains(s.id)).toList();
  }

  void _handleLanguageChanged(AppLanguage next) {
    if (next == _language) return;
    setState(() => _language = next);
    widget.database.setPreference('language', next.code);
    _syncLocalNotifications();
  }

  void _handleSearchChanged(String value) {
    setState(() => _searchQuery = value);
  }

  void _openServicesWithSearch() {
    setState(() => _selectedIndex = 1);
  }

  void _toggleBookmark(BuildContext scaffoldContext, String serviceId) {
    final strings = AppStrings(_language);
    final added = !_bookmarkedIds.contains(serviceId);
    setState(() {
      if (added) {
        _bookmarkedIds.add(serviceId);
      } else {
        _bookmarkedIds.remove(serviceId);
      }
    });
    widget.database.saveBookmarks(_activeUserKey, _bookmarkedIds);
    _recordActivity(
      eventType: added ? 'bookmark_added' : 'bookmark_removed',
      titleEn: added ? 'Scheme Bookmarked' : 'Bookmark Removed',
      titleTa: added ? 'திட்டம் சேமிக்கப்பட்டது' : 'புத்தகக்குறி நீக்கப்பட்டது',
      detailEn: serviceId,
      detailTa: serviceId,
    );

    ScaffoldMessenger.of(scaffoldContext)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added ? strings.savedBookmarkMsg : strings.removedBookmarkMsg,
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.deepBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          action: added
              ? null
              : SnackBarAction(
                  label: strings.undoLabel,
                  textColor: const Color(0xFF86EFAC),
                  onPressed: () {
                    setState(() => _bookmarkedIds.add(serviceId));
                    widget.database
                        .saveBookmarks(_activeUserKey, _bookmarkedIds);
                  },
                ),
        ),
      );
  }

  void _clearAllBookmarks(BuildContext scaffoldContext) {
    final strings = AppStrings(_language);
    setState(() => _bookmarkedIds.clear());
    widget.database.saveBookmarks(_activeUserKey, _bookmarkedIds);
    _showBanner(scaffoldContext, strings.clearedAllBookmarksMsg);
  }

  void _openServiceDetails(BuildContext scaffoldContext, GovService service) {
    final strings = AppStrings(_language);
    Navigator.of(scaffoldContext).push(
      MaterialPageRoute<void>(
        builder: (_) => SchemeDetailScreen(
          service: service,
          strings: strings,
          isBookmarked: _bookmarkedIds.contains(service.id),
          initialCheckedDocs: _checklistProgress[service.id] ?? const <int>{},
          onToggleDocument: (idx) => _toggleDocumentChecklist(service.id, idx),
          onToggleBookmark: () => _toggleBookmark(scaffoldContext, service.id),
          onCompareWithAnother: () =>
              _openSchemeComparison(scaffoldContext, initialFirstId: service.id),
          onStartApplication: () {
            final nextNum = 9200 + _applications.length;
            final refId = 'SAV-TN-2026-$nextNum';
            setState(() {
              _applications.insert(
                0,
                ServiceApplication(
                  referenceId: refId,
                  serviceId: service.id,
                  titleEn: service.titleEn,
                  titleTa: service.titleTa,
                  status: ApplicationStatus.submitted,
                  progress: 0.20,
                  updatedEn: 'Offline draft created • Ready for e-Sevai upload',
                  updatedTa: 'ஆஃப்லைன் வரைவு உருவாக்கப்பட்டது • பதிவேற்றத் தயார்',
                  icon: service.icon,
                ),
              );
              _selectedIndex = 3;
            });
            widget.database.saveApplications(_activeUserKey, _applications);
            _recordActivity(
              eventType: 'application_created',
              titleEn: 'Application Draft Created',
              titleTa: 'விண்ணப்ப வரைவு உருவாக்கப்பட்டது',
              detailEn: '$refId • ${service.titleEn}',
              detailTa: '$refId • ${service.titleTa}',
            );
            _showBanner(scaffoldContext, strings.requestQueuedMsg);
          },
        ),
      ),
    );
  }

  void _openEligibilityChecker(BuildContext scaffoldContext) {
    final strings = AppStrings(_language);
    Navigator.of(scaffoldContext).push(
      MaterialPageRoute<void>(
        builder: (_) => EligibilityCheckerScreen(
          strings: strings,
          language: _language,
          onLanguageChanged: _handleLanguageChanged,
          allServices: _schemes,
          bookmarkedIds: _bookmarkedIds,
          onSelectService: (service) =>
              _openServiceDetails(scaffoldContext, service),
          onToggleBookmark: (id) => _toggleBookmark(scaffoldContext, id),
        ),
      ),
    );
  }

  void _openDocumentChecklist(BuildContext scaffoldContext) {
    final strings = AppStrings(_language);
    Navigator.of(scaffoldContext).push(
      MaterialPageRoute<void>(
        builder: (_) => DocumentChecklistScreen(
          strings: strings,
          language: _language,
          onLanguageChanged: _handleLanguageChanged,
          allServices: _schemes,
          bookmarkedIds: _bookmarkedIds,
          checklistProgress: _checklistProgress,
          onToggleDocument: _toggleDocumentChecklist,
          onResetScheme: _resetSchemeChecklist,
        ),
      ),
    );
  }

  void _openApplicationGuidance(BuildContext scaffoldContext) {
    final strings = AppStrings(_language);
    Navigator.of(scaffoldContext).push(
      MaterialPageRoute<void>(
        builder: (_) => ApplicationGuidanceScreen(
          strings: strings,
          language: _language,
          onLanguageChanged: _handleLanguageChanged,
          allServices: _schemes,
          onSelectService: (service) =>
              _openServiceDetails(scaffoldContext, service),
        ),
      ),
    );
  }

  void _openSchemeComparison(
    BuildContext scaffoldContext, {
    String? initialFirstId,
  }) {
    final strings = AppStrings(_language);
    Navigator.of(scaffoldContext).push(
      MaterialPageRoute<void>(
        builder: (_) => SchemeComparisonScreen(
          strings: strings,
          language: _language,
          onLanguageChanged: _handleLanguageChanged,
          allServices: _schemes,
          initialFirstId: initialFirstId,
          onSelectService: (service) =>
              _openServiceDetails(scaffoldContext, service),
        ),
      ),
    );
  }

  void _openHelpFaq(BuildContext scaffoldContext) {
    final strings = AppStrings(_language);
    Navigator.of(scaffoldContext).push(
      MaterialPageRoute<void>(
        builder: (_) => HelpFaqScreen(
          strings: strings,
          language: _language,
          onLanguageChanged: _handleLanguageChanged,
        ),
      ),
    );
  }

  void _openPrivacyPolicy(BuildContext scaffoldContext) {
    final strings = AppStrings(_language);
    Navigator.of(scaffoldContext).push(
      MaterialPageRoute<void>(
        builder: (_) => PrivacyPolicyScreen(
          strings: strings,
          language: _language,
          onLanguageChanged: _handleLanguageChanged,
        ),
      ),
    );
  }

  Future<void> _openEditProfile(BuildContext scaffoldContext) async {
    final user = _currentUser;
    if (user == null || user.isGuest) return;
    final strings = AppStrings(_language);
    final saved = await showModalBottomSheet<bool>(
      context: scaffoldContext,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditProfileSheet(
        strings: strings,
        user: user,
        onSaveProfile: (newName, newContact) async {
          final outcome = await widget.database.updateUserProfile(
            currentContact: user.contact,
            newFullName: newName,
            newContact: newContact,
          );
          if (!mounted || !outcome.isSuccess || outcome.user == null) {
            return outcome;
          }
          final updatedUser = outcome.user!;
          if (user.contact != updatedUser.contact) {
            await widget.database.saveBookmarks(
              updatedUser.contact,
              _bookmarkedIds,
            );
            await widget.database.saveChecklists(
              updatedUser.contact,
              _checklistProgress,
            );
            await widget.database.saveApplications(
              updatedUser.contact,
              _applications,
            );
          }
          final history = await widget.database.loadActivityHistory(
            updatedUser.contact,
          );
          if (!mounted) return outcome;
          setState(() {
            _currentUser = updatedUser;
            _activityHistory = history;
          });
          return outcome;
        },
      ),
    );
    if (saved == true && mounted && scaffoldContext.mounted) {
      _showBanner(scaffoldContext, AppStrings(_language).profileUpdatedMsg);
    }
  }

  void _openNotifications(
    BuildContext scaffoldContext, {
    bool openSettingsTab = false,
  }) {
    final strings = AppStrings(_language);
    final savedServices =
        _schemes.where((s) => _bookmarkedIds.contains(s.id)).toList();

    Navigator.of(scaffoldContext).push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(
          strings: strings,
          language: _language,
          onLanguageChanged: _handleLanguageChanged,
          notifications: _notifications,
          settings: _notificationSettings,
          initialSettingsTab: openSettingsTab,
          onSettingsChanged: (next) {
            setState(() => _notificationSettings = next);
            widget.notificationStorage.saveSettings(next);
            _syncLocalNotifications();
          },
          onRequestPermission: () async {
            final granted = await _localNotifications.requestPermission();
            if (mounted) {
              setState(() {
                _notificationSettings =
                    _notificationSettings.copyWith(permissionGranted: granted);
              });
              widget.notificationStorage.saveSettings(_notificationSettings);
              _syncLocalNotifications();
            }
            return granted;
          },
          onMarkAllRead: () {
            setState(() {
              _notifications =
                  _notifications.map((n) => n.copyWith(isRead: true)).toList();
            });
            widget.database.saveNotificationHistory(_notifications);
          },
          onClearHistory: () {
            setState(() => _notifications = []);
            widget.database.saveNotificationHistory(_notifications);
          },
          onSendSampleAlert: () async {
            final created = await _localNotifications.sendReminderPreview(
              settings: _notificationSettings,
              savedServices: savedServices,
              checklistProgress: _checklistProgress,
              applications: _applications,
              isTamil: _language == AppLanguage.tamil,
            );
            if (mounted) {
              setState(() => _notifications = [created, ..._notifications]);
              widget.database.saveNotificationHistory(_notifications);
            }
            return created;
          },
        ),
      ),
    );
  }

  void _showBanner(BuildContext scaffoldContext, String message) {
    ScaffoldMessenger.of(scaffoldContext)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.deepBlue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings(_language);
    final allServices = _schemes;
    final popularServices = allServices.where((s) => s.isPopular).toList();
    final savedServices =
        allServices.where((s) => _bookmarkedIds.contains(s.id)).toList();
    final unreadCount = _notifications.where((n) => !n.isRead).length;
    final activeUser = _currentUser ?? const CitizenUser.guest();
    final citizenName =
        activeUser.isGuest ? strings.guestModeBadge : activeUser.fullName;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: strings.appName,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: _showSplash
            ? SplashScreen(
                key: const ValueKey('splash'),
                displayDuration: widget.splashDuration,
                onFinished: () => setState(() => _showSplash = false),
              )
            : _showOnboarding
                ? OnboardingScreen(
                    key: const ValueKey('onboarding'),
                    strings: strings,
                    language: _language,
                    onLanguageChanged: _handleLanguageChanged,
                    onCompleted: () => setState(() => _showOnboarding = false),
                  )
                : _currentUser == null
                    ? _buildAuthScreen(strings)
                    : Builder(
                        key: const ValueKey('shell'),
                builder: (scaffoldContext) {
          final screens = [
            HomeScreen(
              strings: strings,
              language: _language,
              citizenName: citizenName,
              unreadNotifications: unreadCount,
              onLanguageChanged: _handleLanguageChanged,
              onNotificationsTap: () => _openNotifications(scaffoldContext),
              searchController: _searchController,
              onSearchChanged: _handleSearchChanged,
              onSearchSubmitted: _openServicesWithSearch,
              allServices: allServices,
              popularServices: popularServices,
              savedServices: savedServices,
              bookmarkedIds: _bookmarkedIds,
              activeApplicationsCount: _applications.length,
              onOpenServicesTab: () => setState(() {
                _selectedCategory = null;
                _selectedIndex = 1;
              }),
              onOpenSavedTab: () => setState(() => _selectedIndex = 2),
              onOpenEligibilityChecker: () =>
                  _openEligibilityChecker(scaffoldContext),
              onOpenDocumentChecklist: () =>
                  _openDocumentChecklist(scaffoldContext),
              onOpenApplicationGuidance: () =>
                  _openApplicationGuidance(scaffoldContext),
              onSelectCategory: (cat) => setState(() {
                _selectedCategory = cat;
                _selectedIndex = 1;
              }),
              onOpenTrackTab: () => setState(() => _selectedIndex = 3),
              onSelectService: (service) =>
                  _openServiceDetails(scaffoldContext, service),
              onToggleBookmark: (id) => _toggleBookmark(scaffoldContext, id),
              onShowQuickFeedback: (msg) => _showBanner(scaffoldContext, msg),
            ),
            ServicesScreen(
              strings: strings,
              language: _language,
              onLanguageChanged: _handleLanguageChanged,
              services: _filteredServices,
              selectedCategory: _selectedCategory,
              onCategorySelected: (cat) => setState(() => _selectedCategory = cat),
              showBookmarkedOnly: _showBookmarkedOnly,
              onBookmarkedOnlyChanged: (val) =>
                  setState(() => _showBookmarkedOnly = val),
              searchController: _searchController,
              onSearchChanged: _handleSearchChanged,
              onClearFilters: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                  _selectedCategory = null;
                  _showBookmarkedOnly = false;
                });
              },
              bookmarkedIds: _bookmarkedIds,
              onSelectService: (service) =>
                  _openServiceDetails(scaffoldContext, service),
              onToggleBookmark: (id) => _toggleBookmark(scaffoldContext, id),
              onOpenComparison: () => _openSchemeComparison(scaffoldContext),
            ),
            SavedSchemesScreen(
              strings: strings,
              language: _language,
              onLanguageChanged: _handleLanguageChanged,
              savedServices: savedServices,
              onSelectService: (service) =>
                  _openServiceDetails(scaffoldContext, service),
              onRemoveBookmark: (id) => _toggleBookmark(scaffoldContext, id),
              onClearAllBookmarks: () => _clearAllBookmarks(scaffoldContext),
              onBrowseSchemes: () => setState(() {
                _selectedCategory = null;
                _showBookmarkedOnly = false;
                _selectedIndex = 1;
              }),
            ),
            ApplicationsScreen(
              strings: strings,
              language: _language,
              onLanguageChanged: _handleLanguageChanged,
              applications: _applications,
              savedServices: savedServices,
              checklistProgress: _checklistProgress,
              activityHistory: _activityHistory,
              onAdvanceApplication: (refId) =>
                  _advanceApplicationStatus(scaffoldContext, refId),
              onSelectService: (service) =>
                  _openServiceDetails(scaffoldContext, service),
              onOpenChecklist: () => _openDocumentChecklist(scaffoldContext),
              onOpenGuidance: () => _openApplicationGuidance(scaffoldContext),
            ),
            ProfileScreen(
              strings: strings,
              language: _language,
              onLanguageChanged: _handleLanguageChanged,
              user: _currentUser ?? const CitizenUser.guest(),
              isDarkMode: _themeMode == ThemeMode.dark,
              onThemeModeChanged: (isDark) {
                setState(
                  () => _themeMode = isDark ? ThemeMode.dark : ThemeMode.light,
                );
                widget.database.setPreference('dark_mode', isDark.toString());
              },
              savedCount: _bookmarkedIds.length,
              onOpenSavedSchemes: () => setState(() => _selectedIndex = 2),
              onOpenNotificationSettings: () =>
                  _openNotifications(scaffoldContext, openSettingsTab: true),
              onOpenHelpFaq: () => _openHelpFaq(scaffoldContext),
              onOpenPrivacyPolicy: () => _openPrivacyPolicy(scaffoldContext),
              onEditProfile: () => _openEditProfile(scaffoldContext),
              onReplayOnboarding: () => setState(() => _showOnboarding = true),
              onSignOut: () {
                final activeUser = _currentUser;
                if (activeUser != null && !activeUser.isGuest) {
                  widget.database.logActivity(
                    userContact: activeUser.contact,
                    eventType: 'auth_logout',
                    titleEn: 'Signed Out',
                    titleTa: 'வெளியேறினார்',
                    detailEn: 'Ended citizen session safely',
                    detailTa: 'குடிமக்கள் அமர்வு பாதுகாப்பாக முடிந்தது',
                  );
                }
                setState(() {
                  _currentUser = null;
                  _authView = _AuthView.login;
                  _selectedIndex = 0;
                });
              },
            ),
          ];

          return Scaffold(
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: KeyedSubtree(
                    key: ValueKey(_selectedIndex),
                    child: screens[_selectedIndex],
                  ),
                ),
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home_rounded),
                  label: strings.navHome,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.grid_view_outlined),
                  selectedIcon: const Icon(Icons.grid_view_rounded),
                  label: strings.navServices,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.bookmarks_outlined),
                  selectedIcon: const Icon(Icons.bookmarks_rounded),
                  label: strings.navSaved,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.assignment_outlined),
                  selectedIcon: const Icon(Icons.assignment_rounded),
                  label: strings.navTrack,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline_rounded),
                  selectedIcon: const Icon(Icons.person_rounded),
                  label: strings.navProfile,
                ),
              ],
            ),
          );
        },
      ),
      ),
    );
  }

  Widget _buildAuthScreen(AppStrings strings) {
    switch (_authView) {
      case _AuthView.login:
        return LoginScreen(
          key: const ValueKey('auth_login'),
          strings: strings,
          language: _language,
          onLanguageChanged: _handleLanguageChanged,
          onAuthenticate: (contact, password) => widget.database.authenticateUser(
            contact: contact,
            password: password,
          ),
          onLoginSuccess: (user) {
            setState(() => _currentUser = user);
            _reloadUserScopedData(user.contact);
          },
          onOpenRegister: () => setState(() => _authView = _AuthView.register),
          onOpenForgotPassword: () =>
              setState(() => _authView = _AuthView.forgotPassword),
          onOpenGuestLogin: () => setState(() => _authView = _AuthView.guest),
        );
      case _AuthView.register:
        return RegistrationScreen(
          key: const ValueKey('auth_register'),
          strings: strings,
          language: _language,
          onLanguageChanged: _handleLanguageChanged,
          onRegisterAttempt: (name, contact, password) =>
              widget.database.registerUser(
            fullName: name,
            contact: contact,
            password: password,
          ),
          onRegistered: (user) {
            setState(() => _currentUser = user);
            _reloadUserScopedData(user.contact);
          },
          onBackToLogin: () => setState(() => _authView = _AuthView.login),
        );
      case _AuthView.forgotPassword:
        return ForgotPasswordScreen(
          key: const ValueKey('auth_forgot'),
          strings: strings,
          language: _language,
          onLanguageChanged: _handleLanguageChanged,
          onVerifyContact: widget.database.hasUser,
          onUpdatePassword: (contact, newPassword) =>
              widget.database.resetPassword(
            contact: contact,
            newPassword: newPassword,
          ),
          onPasswordResetDone: () =>
              setState(() => _authView = _AuthView.login),
          onBackToLogin: () => setState(() => _authView = _AuthView.login),
        );
      case _AuthView.guest:
        return GuestLoginScreen(
          key: const ValueKey('auth_guest'),
          strings: strings,
          language: _language,
          onLanguageChanged: _handleLanguageChanged,
          onEnterAsGuest: () {
            const guest = CitizenUser.guest();
            setState(() => _currentUser = guest);
            _reloadUserScopedData(guest.contact);
          },
          onBackToLogin: () => setState(() => _authView = _AuthView.login),
        );
    }
  }
}
