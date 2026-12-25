import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/security/password_hasher.dart';
import '../models/app_notification.dart';
import '../models/citizen_user.dart';
import '../models/gov_service.dart';
import '../repositories/gov_service_repository.dart';

/// Represents a persisted activity log entry in `activity_history`.
class ActivityLogEntry {
  const ActivityLogEntry({
    required this.eventType,
    required this.titleEn,
    required this.titleTa,
    required this.detailEn,
    required this.detailTa,
    required this.createdAtIso,
  });

  final String eventType;
  final String titleEn;
  final String titleTa;
  final String detailEn;
  final String detailTa;
  final String createdAtIso;

  String title(bool isTamil) => isTamil ? titleTa : titleEn;
  String detail(bool isTamil) => isTamil ? detailTa : detailEn;

  Map<String, dynamic> toMap() => {
        'event_type': eventType,
        'title_en': titleEn,
        'title_ta': titleTa,
        'detail_en': detailEn,
        'detail_ta': detailTa,
        'created_at': createdAtIso,
      };

  static ActivityLogEntry fromMap(Map<String, dynamic> map) {
    return ActivityLogEntry(
      eventType: map['event_type'] as String? ?? 'activity',
      titleEn: map['title_en'] as String? ?? '',
      titleTa: map['title_ta'] as String? ?? '',
      detailEn: map['detail_en'] as String? ?? '',
      detailTa: map['detail_ta'] as String? ?? '',
      createdAtIso: map['created_at'] as String? ?? '',
    );
  }
}

/// Outcome of an authentication or registration database operation.
class DbAuthOutcome {
  const DbAuthOutcome.success(this.user)
      : errorEn = null,
        errorTa = null;

  const DbAuthOutcome.failure(this.errorEn, this.errorTa) : user = null;

  final CitizenUser? user;
  final String? errorEn;
  final String? errorTa;

  bool get isSuccess => user != null;
  String error(bool isTamil) =>
      isTamil ? (errorTa ?? '') : (errorEn ?? '');
}

/// Unified relational database for users, schemes, bookmarks, checklists, preferences, and activity history.
///
/// Uses SQLite (`sqflite`) on Android/iOS/Desktop/Tests and falls back to structured
/// `SharedPreferences` storage on Web (`kIsWeb`).
class SaveviaDatabase {
  SaveviaDatabase({this.databaseName = 'savevia_app.db'});

  final String databaseName;
  Database? _db;
  bool _prefsFallback = kIsWeb;

  Future<bool> _ensureSqliteReady() async {
    if (_prefsFallback) return false;
    try {
      await _openSqlite();
      return true;
    } on MissingPluginException {
      _prefsFallback = true;
      return false;
    } catch (_) {
      _prefsFallback = true;
      return false;
    }
  }

  static const String _webUsersKey = 'savevia_db_users';
  static const String _webSchemesKey = 'savevia_db_schemes';
  static const String _webBookmarksKey = 'savevia_db_bookmarks';
  static const String _webChecklistsKey = 'savevia_db_checklists';
  static const String _webPrefsKey = 'savevia_db_preferences';
  static const String _webActivityKey = 'savevia_db_activity';
  static const String _webAppsKey = 'savevia_db_applications';

  static const String defaultDemoContact = 'citizen@savevia.in';
  static const String defaultDemoPassword = 'Savevia123';

  Future<Database> _openSqlite() async {
    if (_db != null && _db!.isOpen) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = databaseName == inMemoryDatabasePath
        ? inMemoryDatabasePath
        : p.join(dbPath, databaseName);

    _db = await openDatabase(
      fullPath,
      version: 2,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, _) async {
        await _createTables(db);
        await _seedInitialSqliteData(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          final batch = db.batch();
          for (final scheme in GovServiceRepository.services) {
            batch.insert(
              'schemes',
              _schemeToRow(scheme),
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
          await batch.commit(noResult: true);
        }
      },
    );
    return _db!;
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        contact TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        is_guest INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE schemes (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        title_en TEXT NOT NULL,
        title_ta TEXT NOT NULL,
        subtitle_en TEXT NOT NULL,
        subtitle_ta TEXT NOT NULL,
        department_en TEXT NOT NULL,
        department_ta TEXT NOT NULL,
        eligibility_en TEXT NOT NULL,
        eligibility_ta TEXT NOT NULL,
        fee_en TEXT NOT NULL,
        fee_ta TEXT NOT NULL,
        duration_en TEXT NOT NULL,
        duration_ta TEXT NOT NULL,
        documents_en_json TEXT NOT NULL,
        documents_ta_json TEXT NOT NULL,
        benefits_en_json TEXT NOT NULL,
        benefits_ta_json TEXT NOT NULL,
        steps_en_json TEXT NOT NULL,
        steps_ta_json TEXT NOT NULL,
        official_portal_en TEXT NOT NULL,
        official_portal_ta TEXT NOT NULL,
        official_url TEXT NOT NULL,
        verified_date_en TEXT NOT NULL,
        verified_date_ta TEXT NOT NULL,
        keywords_en_json TEXT NOT NULL,
        keywords_ta_json TEXT NOT NULL,
        is_popular INTEGER NOT NULL DEFAULT 0,
        uses_green_accent INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE bookmarks (
        user_contact TEXT NOT NULL,
        scheme_id TEXT NOT NULL,
        created_at TEXT NOT NULL,
        PRIMARY KEY (user_contact, scheme_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE checklists (
        user_contact TEXT NOT NULL,
        scheme_id TEXT NOT NULL,
        checked_indices_json TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        PRIMARY KEY (user_contact, scheme_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE preferences (
        pref_key TEXT PRIMARY KEY,
        pref_value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tracked_applications (
        user_contact TEXT NOT NULL,
        reference_id TEXT NOT NULL,
        service_id TEXT NOT NULL,
        title_en TEXT NOT NULL,
        title_ta TEXT NOT NULL,
        status TEXT NOT NULL,
        progress REAL NOT NULL,
        updated_en TEXT NOT NULL,
        updated_ta TEXT NOT NULL,
        PRIMARY KEY (user_contact, reference_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE activity_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_contact TEXT NOT NULL,
        event_type TEXT NOT NULL,
        title_en TEXT NOT NULL,
        title_ta TEXT NOT NULL,
        detail_en TEXT NOT NULL,
        detail_ta TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _seedInitialSqliteData(Database db) async {
    final now = DateTime.now().toIso8601String();
    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hashPassword(defaultDemoPassword, salt);

    await db.insert('users', {
      'full_name': 'Karthik Sundaram',
      'contact': defaultDemoContact,
      'password_hash': hash,
      'password_salt': salt,
      'is_guest': 0,
      'created_at': now,
      'updated_at': now,
    });

    final batch = db.batch();
    for (final scheme in GovServiceRepository.services) {
      batch.insert('schemes', _schemeToRow(scheme));
    }
    await batch.commit(noResult: true);
  }

  Map<String, dynamic> _schemeToRow(GovService s) => {
        'id': s.id,
        'category': s.category.name,
        'title_en': s.titleEn,
        'title_ta': s.titleTa,
        'subtitle_en': s.subtitleEn,
        'subtitle_ta': s.subtitleTa,
        'department_en': s.departmentEn,
        'department_ta': s.departmentTa,
        'eligibility_en': s.eligibilityEn,
        'eligibility_ta': s.eligibilityTa,
        'fee_en': s.feeEn,
        'fee_ta': s.feeTa,
        'duration_en': s.durationEn,
        'duration_ta': s.durationTa,
        'documents_en_json': jsonEncode(s.documentsEn),
        'documents_ta_json': jsonEncode(s.documentsTa),
        'benefits_en_json': jsonEncode(s.benefitsEn),
        'benefits_ta_json': jsonEncode(s.benefitsTa),
        'steps_en_json': jsonEncode(s.stepsEn),
        'steps_ta_json': jsonEncode(s.stepsTa),
        'official_portal_en': s.officialPortalEn,
        'official_portal_ta': s.officialPortalTa,
        'official_url': s.officialUrl,
        'verified_date_en': s.verifiedDateEn,
        'verified_date_ta': s.verifiedDateTa,
        'keywords_en_json': jsonEncode(s.keywordsEn),
        'keywords_ta_json': jsonEncode(s.keywordsTa),
        'is_popular': s.isPopular ? 1 : 0,
        'uses_green_accent': s.usesGreenAccent ? 1 : 0,
      };

  GovService _schemeFromRow(Map<String, dynamic> row) {
    final id = row['id'] as String;
    final catName = row['category'] as String? ?? 'identity';
    final category = ServiceCategory.values.firstWhere(
      (c) => c.name == catName,
      orElse: () => ServiceCategory.identity,
    );
    final constantIcon = GovServiceRepository.services
            .where((s) => s.id == id)
            .map((s) => s.icon)
            .firstOrNull ??
        category.icon;

    List<String> decodeStrings(String key) {
      final raw = row[key] as String? ?? '[]';
      return (jsonDecode(raw) as List).cast<String>();
    }

    return GovService(
      id: id,
      category: category,
      icon: constantIcon,
      titleEn: row['title_en'] as String,
      titleTa: row['title_ta'] as String,
      subtitleEn: row['subtitle_en'] as String,
      subtitleTa: row['subtitle_ta'] as String,
      departmentEn: row['department_en'] as String,
      departmentTa: row['department_ta'] as String,
      eligibilityEn: row['eligibility_en'] as String,
      eligibilityTa: row['eligibility_ta'] as String,
      feeEn: row['fee_en'] as String,
      feeTa: row['fee_ta'] as String,
      durationEn: row['duration_en'] as String,
      durationTa: row['duration_ta'] as String,
      documentsEn: decodeStrings('documents_en_json'),
      documentsTa: decodeStrings('documents_ta_json'),
      benefitsEn: decodeStrings('benefits_en_json'),
      benefitsTa: decodeStrings('benefits_ta_json'),
      stepsEn: decodeStrings('steps_en_json'),
      stepsTa: decodeStrings('steps_ta_json'),
      officialPortalEn: row['official_portal_en'] as String,
      officialPortalTa: row['official_portal_ta'] as String,
      officialUrl: row['official_url'] as String,
      verifiedDateEn: row['verified_date_en'] as String,
      verifiedDateTa: row['verified_date_ta'] as String,
      keywordsEn: decodeStrings('keywords_en_json'),
      keywordsTa: decodeStrings('keywords_ta_json'),
      isPopular: (row['is_popular'] as int? ?? 0) == 1,
      usesGreenAccent: (row['uses_green_accent'] as int? ?? 0) == 1,
    );
  }

  /// Closes the database connection cleanly (used in tests and teardown).
  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }

  // ---------------------------------------------------------------------------
  // 1. USERS & AUTHENTICATION
  // ---------------------------------------------------------------------------

  String _normalizeContact(String raw) => raw.trim().toLowerCase();

  Future<DbAuthOutcome> registerUser({
    required String fullName,
    required String contact,
    required String password,
  }) async {
    final normalized = _normalizeContact(contact);
    final trimmedName = fullName.trim();
    final now = DateTime.now().toIso8601String();
    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hashPassword(password, salt);

    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final users = await _ensureWebSeedUsers(prefs);
      if (users.any((u) => u['contact'] == normalized)) {
        return const DbAuthOutcome.failure(
          'An account with this email or mobile already exists.',
          'இந்த மின்னஞ்சல் அல்லது கைபேசி எண்ணில் ஏற்கனவே கணக்கு உள்ளது.',
        );
      }
      users.add({
        'full_name': trimmedName,
        'contact': normalized,
        'password_hash': hash,
        'password_salt': salt,
        'is_guest': 0,
        'created_at': now,
        'updated_at': now,
      });
      await prefs.setString(_webUsersKey, jsonEncode(users));
    } else {
      final db = await _openSqlite();
      final existing = await db.query(
        'users',
        where: 'contact = ?',
        whereArgs: [normalized],
      );
      if (existing.isNotEmpty) {
        return const DbAuthOutcome.failure(
          'An account with this email or mobile already exists.',
          'இந்த மின்னஞ்சல் அல்லது கைபேசி எண்ணில் ஏற்கனவே கணக்கு உள்ளது.',
        );
      }
      await db.insert('users', {
        'full_name': trimmedName,
        'contact': normalized,
        'password_hash': hash,
        'password_salt': salt,
        'is_guest': 0,
        'created_at': now,
        'updated_at': now,
      });
    }

    await logActivity(
      userContact: normalized,
      eventType: 'auth_register',
      titleEn: 'Citizen Account Registered',
      titleTa: 'புதிய குடிமகன் கணக்கு உருவாக்கப்பட்டது',
      detailEn: 'Account created securely for $normalized',
      detailTa: '$normalized கணக்கு பாதுகாப்பாக உருவாக்கப்பட்டது',
    );
    return DbAuthOutcome.success(
      CitizenUser(fullName: trimmedName, contact: normalized, isGuest: false),
    );
  }

  Future<DbAuthOutcome> authenticateUser({
    required String contact,
    required String password,
  }) async {
    final normalized = _normalizeContact(contact);
    Map<String, dynamic>? row;

    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final users = await _ensureWebSeedUsers(prefs);
      row = users.where((u) => u['contact'] == normalized).firstOrNull;
    } else {
      final db = await _openSqlite();
      final rows = await db.query(
        'users',
        where: 'contact = ?',
        whereArgs: [normalized],
      );
      row = rows.firstOrNull;
    }

    if (row == null) {
      return const DbAuthOutcome.failure(
        'Account not found. Please register or continue as guest.',
        'கணக்கு கிடைக்கவில்லை. பதிவு செய்யவும் அல்லது விருந்தினராகத் தொடரவும்.',
      );
    }

    final salt = row['password_salt'] as String;
    final hash = row['password_hash'] as String;
    if (!PasswordHasher.verifyPassword(password, salt, hash)) {
      return const DbAuthOutcome.failure(
        'Incorrect password. Please try again.',
        'கடவுச்சொல் தவறானது. மீண்டும் முயற்சிக்கவும்.',
      );
    }

    await logActivity(
      userContact: normalized,
      eventType: 'auth_login',
      titleEn: 'Signed In',
      titleTa: 'உள்நுழைவு வெற்றிகரம்',
      detailEn: 'Signed in securely as ${row['full_name']}',
      detailTa: '${row['full_name']} ஆகப் பாதுகாப்பாக உள்நுழைந்தார்',
    );

    return DbAuthOutcome.success(
      CitizenUser(
        fullName: row['full_name'] as String,
        contact: normalized,
        isGuest: false,
      ),
    );
  }

  Future<bool> hasUser(String contact) async {
    final normalized = _normalizeContact(contact);
    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final users = await _ensureWebSeedUsers(prefs);
      return users.any((u) => u['contact'] == normalized);
    }
    final db = await _openSqlite();
    final rows = await db.query(
      'users',
      columns: ['id'],
      where: 'contact = ?',
      whereArgs: [normalized],
    );
    return rows.isNotEmpty;
  }

  Future<bool> resetPassword({
    required String contact,
    required String newPassword,
  }) async {
    final normalized = _normalizeContact(contact);
    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hashPassword(newPassword, salt);
    final now = DateTime.now().toIso8601String();

    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final users = await _ensureWebSeedUsers(prefs);
      final idx = users.indexWhere((u) => u['contact'] == normalized);
      if (idx == -1) return false;
      users[idx]['password_salt'] = salt;
      users[idx]['password_hash'] = hash;
      users[idx]['updated_at'] = now;
      await prefs.setString(_webUsersKey, jsonEncode(users));
    } else {
      final db = await _openSqlite();
      final updated = await db.update(
        'users',
        {
          'password_salt': salt,
          'password_hash': hash,
          'updated_at': now,
        },
        where: 'contact = ?',
        whereArgs: [normalized],
      );
      if (updated == 0) return false;
    }

    await logActivity(
      userContact: normalized,
      eventType: 'auth_reset',
      titleEn: 'Password Updated',
      titleTa: 'கடவுச்சொல் மாற்றப்பட்டது',
      detailEn: 'Password hash updated securely',
      detailTa: 'புதிய கடவுச்சொல் பாதுகாப்பாகச் சேமிக்கப்பட்டது',
    );
    return true;
  }

  /// Updates the citizen's display name and contact in the users table.
  Future<DbAuthOutcome> updateUserProfile({
    required String currentContact,
    required String newFullName,
    required String newContact,
  }) async {
    final oldNorm = _normalizeContact(currentContact);
    final newNorm = _normalizeContact(newContact);
    final trimmedName = newFullName.trim();
    final now = DateTime.now().toIso8601String();

    if (oldNorm == const CitizenUser.guest().contact) {
      return DbAuthOutcome.success(
        CitizenUser(fullName: trimmedName, contact: newNorm, isGuest: true),
      );
    }

    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final users = await _ensureWebSeedUsers(prefs);
      if (newNorm != oldNorm && users.any((u) => u['contact'] == newNorm)) {
        return const DbAuthOutcome.failure(
          'This email or mobile is already registered.',
          'இந்த மின்னஞ்சல் அல்லது கைபேசி எண் ஏற்கனவே பதிவில் உள்ளது.',
        );
      }
      final idx = users.indexWhere((u) => u['contact'] == oldNorm);
      if (idx != -1) {
        users[idx]['full_name'] = trimmedName;
        users[idx]['contact'] = newNorm;
        users[idx]['updated_at'] = now;
        await prefs.setString(_webUsersKey, jsonEncode(users));
      }
    } else {
      final db = await _openSqlite();
      if (newNorm != oldNorm) {
        final conflict = await db.query(
          'users',
          where: 'contact = ?',
          whereArgs: [newNorm],
        );
        if (conflict.isNotEmpty) {
          return const DbAuthOutcome.failure(
            'This email or mobile is already registered.',
            'இந்த மின்னஞ்சல் அல்லது கைபேசி எண் ஏற்கனவே பதிவில் உள்ளது.',
          );
        }
      }
      await db.update(
        'users',
        {
          'full_name': trimmedName,
          'contact': newNorm,
          'updated_at': now,
        },
        where: 'contact = ?',
        whereArgs: [oldNorm],
      );
    }

    await logActivity(
      userContact: newNorm,
      eventType: 'profile_updated',
      titleEn: 'Profile Updated',
      titleTa: 'சுயவிவரம் புதுப்பிக்கப்பட்டது',
      detailEn: '$trimmedName ($newNorm)',
      detailTa: '$trimmedName ($newNorm)',
    );

    return DbAuthOutcome.success(
      CitizenUser(fullName: trimmedName, contact: newNorm, isGuest: false),
    );
  }

  Future<List<Map<String, dynamic>>> _ensureWebSeedUsers(
    SharedPreferences prefs,
  ) async {
    final existing = _decodeWebMapList(prefs.getString(_webUsersKey));
    if (existing.isNotEmpty) return existing;

    final now = DateTime.now().toIso8601String();
    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hashPassword(defaultDemoPassword, salt);
    final seeded = <Map<String, dynamic>>[
      {
        'full_name': 'Karthik Sundaram',
        'contact': defaultDemoContact,
        'password_hash': hash,
        'password_salt': salt,
        'is_guest': 0,
        'created_at': now,
        'updated_at': now,
      },
    ];
    await prefs.setString(_webUsersKey, jsonEncode(seeded));
    return seeded;
  }

  // ---------------------------------------------------------------------------
  // 2. SCHEMES
  // ---------------------------------------------------------------------------

  Future<List<GovService>> loadSchemes() async {
    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final rows = GovServiceRepository.services.map(_schemeToRow).toList();
      await prefs.setString(_webSchemesKey, jsonEncode(rows));
      return rows.map(_schemeFromRow).toList();
    }

    final db = await _openSqlite();
    final rows = await db.query('schemes');
    return rows.map(_schemeFromRow).toList();
  }

  // ---------------------------------------------------------------------------
  // 3. BOOKMARKS
  // ---------------------------------------------------------------------------

  Future<Set<String>> loadBookmarks(String userContact) async {
    final initializedKey = 'bookmarks_initialized_$userContact';
    final isInitialized = await getPreference(initializedKey);

    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final all = _decodeWebMapList(prefs.getString(_webBookmarksKey));
      if (isInitialized == null) {
        final defaults = {'srv_community_cert', 'srv_patta_chitta'};
        await saveBookmarks(userContact, defaults);
        return defaults;
      }
      return all
          .where((r) => r['user_contact'] == userContact)
          .map((r) => r['scheme_id'] as String)
          .toSet();
    }

    final db = await _openSqlite();
    if (isInitialized == null) {
      final defaults = {'srv_community_cert', 'srv_patta_chitta'};
      await saveBookmarks(userContact, defaults);
      return defaults;
    }

    final rows = await db.query(
      'bookmarks',
      columns: ['scheme_id'],
      where: 'user_contact = ?',
      whereArgs: [userContact],
    );
    return rows.map((r) => r['scheme_id'] as String).toSet();
  }

  Future<void> saveBookmarks(String userContact, Set<String> schemeIds) async {
    final now = DateTime.now().toIso8601String();
    await setPreference('bookmarks_initialized_$userContact', '1');

    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final all = _decodeWebMapList(prefs.getString(_webBookmarksKey))
          .where((r) => r['user_contact'] != userContact)
          .toList();
      for (final id in schemeIds) {
        all.add({
          'user_contact': userContact,
          'scheme_id': id,
          'created_at': now,
        });
      }
      await prefs.setString(_webBookmarksKey, jsonEncode(all));
      return;
    }

    final db = await _openSqlite();
    await db.transaction((txn) async {
      await txn.delete(
        'bookmarks',
        where: 'user_contact = ?',
        whereArgs: [userContact],
      );
      for (final id in schemeIds) {
        await txn.insert('bookmarks', {
          'user_contact': userContact,
          'scheme_id': id,
          'created_at': now,
        });
      }
    });
  }

  // ---------------------------------------------------------------------------
  // 4. CHECKLISTS
  // ---------------------------------------------------------------------------

  Future<Map<String, Set<int>>> loadChecklists(String userContact) async {
    final result = <String, Set<int>>{};
    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final all = _decodeWebMapList(prefs.getString(_webChecklistsKey));
      for (final row in all.where((r) => r['user_contact'] == userContact)) {
        final indices =
            (jsonDecode(row['checked_indices_json'] as String) as List)
                .whereType<int>()
                .toSet();
        result[row['scheme_id'] as String] = indices;
      }
      return result;
    }

    final db = await _openSqlite();
    final rows = await db.query(
      'checklists',
      where: 'user_contact = ?',
      whereArgs: [userContact],
    );
    for (final row in rows) {
      final indices =
          (jsonDecode(row['checked_indices_json'] as String) as List)
              .whereType<int>()
              .toSet();
      result[row['scheme_id'] as String] = indices;
    }
    return result;
  }

  Future<void> saveChecklists(
    String userContact,
    Map<String, Set<int>> progress,
  ) async {
    final now = DateTime.now().toIso8601String();
    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final all = _decodeWebMapList(prefs.getString(_webChecklistsKey))
          .where((r) => r['user_contact'] != userContact)
          .toList();
      for (final entry in progress.entries) {
        if (entry.value.isNotEmpty) {
          final sorted = entry.value.toList()..sort();
          all.add({
            'user_contact': userContact,
            'scheme_id': entry.key,
            'checked_indices_json': jsonEncode(sorted),
            'updated_at': now,
          });
        }
      }
      await prefs.setString(_webChecklistsKey, jsonEncode(all));
      return;
    }

    final db = await _openSqlite();
    await db.transaction((txn) async {
      await txn.delete(
        'checklists',
        where: 'user_contact = ?',
        whereArgs: [userContact],
      );
      for (final entry in progress.entries) {
        if (entry.value.isNotEmpty) {
          final sorted = entry.value.toList()..sort();
          await txn.insert('checklists', {
            'user_contact': userContact,
            'scheme_id': entry.key,
            'checked_indices_json': jsonEncode(sorted),
            'updated_at': now,
          });
        }
      }
    });
  }

  // ---------------------------------------------------------------------------
  // 5. PREFERENCES
  // ---------------------------------------------------------------------------

  Future<String?> getPreference(String key) async {
    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_webPrefsKey);
      if (raw == null) return null;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return map[key] as String?;
    }

    final db = await _openSqlite();
    final rows = await db.query(
      'preferences',
      columns: ['pref_value'],
      where: 'pref_key = ?',
      whereArgs: [key],
    );
    return rows.firstOrNull?['pref_value'] as String?;
  }

  Future<void> setPreference(String key, String value) async {
    final now = DateTime.now().toIso8601String();
    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_webPrefsKey);
      final map = raw == null
          ? <String, dynamic>{}
          : Map<String, dynamic>.from(jsonDecode(raw) as Map);
      map[key] = value;
      await prefs.setString(_webPrefsKey, jsonEncode(map));
      return;
    }

    final db = await _openSqlite();
    await db.insert(
      'preferences',
      {'pref_key': key, 'pref_value': value, 'updated_at': now},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------------------------------------------------------------------
  // 6. ACTIVITY HISTORY & TRACKED APPLICATIONS
  // ---------------------------------------------------------------------------

  Future<List<ServiceApplication>> loadApplications(String userContact) async {
    final initializedKey = 'apps_initialized_$userContact';
    final isInitialized = await getPreference(initializedKey);

    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      if (isInitialized == null) {
        final seeded = [...GovServiceRepository.initialApplications];
        await saveApplications(userContact, seeded);
        return seeded;
      }
      final all = _decodeWebMapList(prefs.getString(_webAppsKey));
      return all
          .where((r) => r['user_contact'] == userContact)
          .map(_appFromRow)
          .toList();
    }

    final db = await _openSqlite();
    if (isInitialized == null) {
      final seeded = [...GovServiceRepository.initialApplications];
      await saveApplications(userContact, seeded);
      return seeded;
    }
    final rows = await db.query(
      'tracked_applications',
      where: 'user_contact = ?',
      whereArgs: [userContact],
    );
    return rows.map(_appFromRow).toList();
  }

  Future<void> saveApplications(
    String userContact,
    List<ServiceApplication> apps,
  ) async {
    await setPreference('apps_initialized_$userContact', '1');
    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final all = _decodeWebMapList(prefs.getString(_webAppsKey))
          .where((r) => r['user_contact'] != userContact)
          .toList();
      for (final app in apps) {
        all.add(_appToRow(userContact, app));
      }
      await prefs.setString(_webAppsKey, jsonEncode(all));
      return;
    }

    final db = await _openSqlite();
    await db.transaction((txn) async {
      await txn.delete(
        'tracked_applications',
        where: 'user_contact = ?',
        whereArgs: [userContact],
      );
      for (final app in apps) {
        await txn.insert('tracked_applications', _appToRow(userContact, app));
      }
    });
  }

  Map<String, dynamic> _appToRow(String userContact, ServiceApplication a) => {
        'user_contact': userContact,
        'reference_id': a.referenceId,
        'service_id': a.serviceId,
        'title_en': a.titleEn,
        'title_ta': a.titleTa,
        'status': a.status.name,
        'progress': a.progress,
        'updated_en': a.updatedEn,
        'updated_ta': a.updatedTa,
      };

  ServiceApplication _appFromRow(Map<String, dynamic> row) {
    final serviceId = row['service_id'] as String? ?? '';
    final icon = GovServiceRepository.services
            .where((s) => s.id == serviceId)
            .map((s) => s.icon)
            .firstOrNull ??
        Icons.assignment_rounded;
    final statusName = row['status'] as String? ?? 'submitted';
    final status = ApplicationStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => ApplicationStatus.submitted,
    );
    return ServiceApplication(
      referenceId: row['reference_id'] as String,
      serviceId: serviceId,
      titleEn: row['title_en'] as String,
      titleTa: row['title_ta'] as String,
      status: status,
      progress: (row['progress'] as num).toDouble(),
      updatedEn: row['updated_en'] as String,
      updatedTa: row['updated_ta'] as String,
      icon: icon,
    );
  }

  Future<void> logActivity({
    required String userContact,
    required String eventType,
    required String titleEn,
    required String titleTa,
    required String detailEn,
    required String detailTa,
  }) async {
    final now = DateTime.now().toIso8601String();
    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final all = _decodeWebMapList(prefs.getString(_webActivityKey));
      all.insert(0, {
        'user_contact': userContact,
        'event_type': eventType,
        'title_en': titleEn,
        'title_ta': titleTa,
        'detail_en': detailEn,
        'detail_ta': detailTa,
        'created_at': now,
      });
      await prefs.setString(
        _webActivityKey,
        jsonEncode(all.take(100).toList()),
      );
      return;
    }

    final db = await _openSqlite();
    await db.insert('activity_history', {
      'user_contact': userContact,
      'event_type': eventType,
      'title_en': titleEn,
      'title_ta': titleTa,
      'detail_en': detailEn,
      'detail_ta': detailTa,
      'created_at': now,
    });
  }

  Future<List<ActivityLogEntry>> loadActivityHistory(
    String userContact, {
    int limit = 20,
  }) async {
    if (!await _ensureSqliteReady()) {
      final prefs = await SharedPreferences.getInstance();
      final all = _decodeWebMapList(prefs.getString(_webActivityKey))
          .where((r) => r['user_contact'] == userContact)
          .take(limit);
      return all.map(ActivityLogEntry.fromMap).toList();
    }

    final db = await _openSqlite();
    final rows = await db.query(
      'activity_history',
      where: 'user_contact = ?',
      whereArgs: [userContact],
      orderBy: 'id DESC',
      limit: limit,
    );
    return rows.map(ActivityLogEntry.fromMap).toList();
  }

  List<Map<String, dynamic>> _decodeWebMapList(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded.whereType<Map<String, dynamic>>().toList();
  }

  // Notification history helper backed by `preferences` table
  Future<List<AppNotification>> loadNotificationHistory() async {
    final raw = await getPreference('notification_history');
    if (raw == null) {
      final seeded = [...NotificationSeed.items];
      await saveNotificationHistory(seeded);
      return seeded;
    }
    if (raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [...NotificationSeed.items];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(AppNotification.fromJson)
        .toList();
  }

  Future<void> saveNotificationHistory(List<AppNotification> items) async {
    await setPreference(
      'notification_history',
      jsonEncode(items.map((n) => n.toJson()).toList()),
    );
  }
}
