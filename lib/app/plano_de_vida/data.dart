import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class PlanoDeVida {
  bool _weekdaysColumnEnsured = false;

  Future<Database> initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'plano_de_vida.db');

    final exist = await databaseExists(path);

    if (exist) {
      return await openDatabase(path);
    } else {
      try {
        await Directory(dirname(path)).create(recursive: true);
      } catch (_) {}

      final ByteData data = await rootBundle.load(
        join('assets', 'plano_de_vida.db'),
      );
      final List<int> bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );

      await File(path).writeAsBytes(bytes, flush: true);

      return await openDatabase(path);
    }
  }

  Future<void> _ensureWeekdaysColumnOnce(Database db) async {
    if (_weekdaysColumnEnsured) return;
    await db
        .execute(
          'ALTER TABLE data ADD COLUMN weekdays TEXT DEFAULT "1,2,3,4,5,6,7"',
        )
        .catchError((_) {});
    _weekdaysColumnEnsured = true;
  }

  Future<int> getId(String title) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT id FROM data WHERE title = ?',
      [title],
    );
    if (maps.isEmpty) return -1;
    return (maps[0]['id'] as num).toInt();
  }

  Future<bool> getIsCustom(String title) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT isCustom FROM data WHERE title = ?',
      [title],
    );
    if (maps.isEmpty) return false;
    return maps[0]['isCustom'] == 1;
  }

  Future<bool> getIsSelected(String title) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT isSelected FROM data WHERE title = ?',
      [title],
    );
    if (maps.isEmpty) return false;
    return maps[0]['isSelected'] == 1;
  }

  Future<bool> getIsCompleted(String title) async {
    final db = await initDb();
    final now = DateTime.now();
    final today = '${now.day}/${now.month}/${now.year}';
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT completedDates FROM data WHERE title = ?',
      [title],
    );
    if (maps.isEmpty) return false;
    final rawDates = maps[0]['completedDates'] as String?;
    if (rawDates == null || rawDates.isEmpty) return false;
    final dateList = rawDates.split(',').map((e) => e.trim());
    return dateList.contains(today);
  }

  Future<bool> getIsNotification(String title) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT isNotification FROM data WHERE title = ?',
      [title],
    );
    if (maps.isEmpty) return false;
    return maps[0]['isNotification'] == 1;
  }

  Future<Map<String, dynamic>> getTitleAndNotificationTimes() async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT title, notificationTimes FROM data',
    );
    final resultMap = <String, dynamic>{};
    for (final map in maps) {
      resultMap[map['title']] = map['notificationTimes'];
    }
    return resultMap;
  }

  Future<Map<String, dynamic>> getTitleAndCompletedDates() async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT title, completedDates FROM data',
    );
    final resultMap = <String, dynamic>{};
    for (final map in maps) {
      resultMap[map['title']] = map['completedDates'];
    }
    return resultMap;
  }

  Future<Map<String, dynamic>> getTitleAndWeekdays() async {
    final db = await initDb();
    await _ensureWeekdaysColumnOnce(db);

    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT title, weekdays FROM data',
    );
    final resultMap = <String, dynamic>{};
    for (final map in maps) {
      resultMap[map['title']] = map['weekdays'] ?? '1,2,3,4,5,6,7';
    }
    return resultMap;
  }

  Future<List<String>> getAllTitles() async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT title FROM data ORDER BY id',
    );
    return List.generate(maps.length, (i) => maps[i]['title'] as String);
  }

  Future<List<String>> getTitleisCustom() async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT title FROM data WHERE isCustom = 1',
    );
    return List.generate(maps.length, (i) => maps[i]['title'] as String);
  }

  Future<List<String>> getTitleisSelected() async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT title FROM data WHERE isSelected = 1',
    );
    return List.generate(maps.length, (i) => maps[i]['title'] as String);
  }

  Future<List<String>> getTitleisCompleted(String date) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT title, completedDates FROM data',
    );
    final completedTitles = <String>[];
    for (final map in maps) {
      final rawDates = map['completedDates'] as String?;
      if (rawDates != null && rawDates.isNotEmpty) {
        final dateList = rawDates.split(',').map((e) => e.trim());
        if (dateList.contains(date)) {
          completedTitles.add(map['title'] as String);
        }
      }
    }
    return completedTitles;
  }

  Future<List<String>> getTitleisNotification() async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT title FROM data WHERE isNotification = 1',
    );
    return List.generate(maps.length, (i) => maps[i]['title'] as String);
  }

  Future<void> toggleisSelected(String title) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT isSelected FROM data WHERE title = ?',
      [title],
    );
    if (maps.isEmpty) return;
    final nextValue = maps[0]['isSelected'] == 1 ? 0 : 1;
    await db.rawUpdate('UPDATE data SET isSelected = ? WHERE title = ?', [
      nextValue,
      title,
    ]);
  }

  Future<void> activateisNotification(String title) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT isNotification FROM data WHERE title = ?',
      [title],
    );
    if (maps.isEmpty) return;
    if (maps[0]['isNotification'] == 0) {
      await db.rawUpdate('UPDATE data SET isNotification = ? WHERE title = ?', [
        1,
        title,
      ]);
    }
  }

  Future<void> deactivateisNotification(String title) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT isNotification FROM data WHERE title = ?',
      [title],
    );
    if (maps.isEmpty) return;
    if (maps[0]['isNotification'] == 1) {
      await db.rawUpdate('UPDATE data SET isNotification = ? WHERE title = ?', [
        0,
        title,
      ]);
    }
  }

  Future<void> insertNotificationTime(String title, String time) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT notificationTimes FROM data WHERE title = ?',
      [title],
    );
    if (maps.isEmpty) return;
    final current = maps[0]['notificationTimes'] as String?;
    if (current == null || current.trim().isEmpty) {
      await db.rawUpdate(
        'UPDATE data SET notificationTimes = ? WHERE title = ?',
        [time, title],
      );
    } else {
      await db.rawUpdate(
        'UPDATE data SET notificationTimes = ? WHERE title = ?',
        ['$current,$time', title],
      );
    }
  }

  Future<void> deleteNotificationTime(String title, String time) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT notificationTimes FROM data WHERE title = ?',
      [title],
    );
    if (maps.isEmpty) return;
    final current = maps[0]['notificationTimes'] as String?;
    if (current == null || current.trim().isEmpty) return;

    final timeList = current
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    timeList.remove(time.trim());
    await db.rawUpdate(
      'UPDATE data SET notificationTimes = ? WHERE title = ?',
      [timeList.isEmpty ? null : timeList.join(','), title],
    );
  }

  Future<void> insertCompletedDate(String title, String date) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT completedDates FROM data WHERE title = ?',
      [title],
    );
    if (maps.isEmpty) return;
    final rawDates = maps[0]['completedDates'] as String?;
    if (rawDates == null || rawDates.isEmpty) {
      await db.rawUpdate('UPDATE data SET completedDates = ? WHERE title = ?', [
        date,
        title,
      ]);
    } else {
      final dateList = rawDates
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (!dateList.contains(date)) {
        dateList.add(date);
        await db.rawUpdate(
          'UPDATE data SET completedDates = ? WHERE title = ?',
          [dateList.join(','), title],
        );
      }
    }
  }

  Future<void> deleteCompletedDate(String title, String date) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT completedDates FROM data WHERE title = ?',
      [title],
    );
    if (maps.isEmpty) return;
    final rawDates = maps[0]['completedDates'] as String?;
    if (rawDates == null || rawDates.isEmpty) return;
    final dateList = rawDates
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    dateList.remove(date);
    await db.rawUpdate('UPDATE data SET completedDates = ? WHERE title = ?', [
      dateList.isEmpty ? null : dateList.join(','),
      title,
    ]);
  }

  Future<void> insertNewItem(
    String title,
    int isCustom,
    int isSelected,
    int isCompleted,
    int isNotification,
  ) async {
    final db = await initDb();
    await _ensureWeekdaysColumnOnce(db);
    await db.rawInsert(
      'INSERT INTO data(title, isCustom, isSelected, isCompleted, isNotification, weekdays) '
      'VALUES(?, ?, ?, ?, ?, ?)',
      [title, isCustom, isSelected, isCompleted, isNotification, '1,2,3,4,5,6,7'],
    );
  }

  Future<void> deleteItem(String title) async {
    final db = await initDb();
    await db.rawDelete('DELETE FROM data WHERE title = ?', [title]);
  }

  Future<void> updateWeekdays(String title, String weekdays) async {
    final db = await initDb();
    await _ensureWeekdaysColumnOnce(db);
    await db.rawUpdate('UPDATE data SET weekdays = ? WHERE title = ?', [
      weekdays,
      title,
    ]);
  }

  Future<String> getWeekdays(String title) async {
    final db = await initDb();
    await _ensureWeekdaysColumnOnce(db);
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT weekdays FROM data WHERE title = ?',
      [title],
    );
    return maps.isNotEmpty
        ? (maps[0]['weekdays'] as String? ?? '1,2,3,4,5,6,7')
        : '1,2,3,4,5,6,7';
  }

  /// Gera ID determinístico e livre de colisão/overflow 32-bit para um horário e dia da semana (0=diário, 1..7=Seg..Dom).
  int generateNotificationId(int itemId, String time, {int weekday = 0}) {
    final match = RegExp(
      r'(\d+):(\d+)\s*(AM|PM|am|pm)?',
    ).firstMatch(time.trim());
    int minutesOfDay;
    if (match != null) {
      var hour = int.parse(match.group(1)!);
      final minute = int.parse(match.group(2)!);
      final amPm = match.group(3)?.toUpperCase();
      if (amPm == 'PM' && hour != 12) hour += 12;
      if (amPm == 'AM' && hour == 12) hour = 0;
      minutesOfDay = (hour.clamp(0, 23) * 60) + minute.clamp(0, 59);
    } else {
      final digits = time.replaceAll(RegExp(r'[^0-9]'), '');
      minutesOfDay = (int.tryParse(digits) ?? 0) % 1440;
    }

    final safeWeekday = weekday.clamp(0, 7);
    final safeItemId = itemId < 0 ? 0 : itemId;
    return (safeItemId * 11520 + minutesOfDay * 8 + safeWeekday) & 0x7FFFFFFF;
  }

  Future<int> getNotificationIdForTime(
    String title,
    String time, {
    int weekday = 0,
  }) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT id, notificationTimes FROM data WHERE title = ?',
      [title],
    );

    if (maps.isEmpty || maps[0]['notificationTimes'] == null) {
      return -1;
    }

    final itemId = (maps[0]['id'] as num).toInt();
    final times = (maps[0]['notificationTimes'] as String)
        .split(',')
        .map((e) => e.trim())
        .toList();

    if (!times.contains(time.trim())) {
      return -1;
    }

    return generateNotificationId(itemId, time, weekday: weekday);
  }

  /// Retorna todos os IDs possíveis (diário + 7 dias da semana) para cancelar com segurança.
  Future<List<int>> getAllNotificationIdsForTitle(String title) async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT id, notificationTimes FROM data WHERE title = ?',
      [title],
    );

    if (maps.isEmpty || maps[0]['notificationTimes'] == null) {
      return [];
    }

    final itemId = (maps[0]['id'] as num).toInt();
    final times = (maps[0]['notificationTimes'] as String)
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty);
    final notificationIds = <int>[];

    for (final time in times) {
      for (var weekday = 0; weekday <= 7; weekday++) {
        notificationIds.add(
          generateNotificationId(itemId, time, weekday: weekday),
        );
      }
    }

    return notificationIds;
  }

  Future<Map<String, int>> getTitleAndNotificationId() async {
    final db = await initDb();
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT id, title, notificationTimes FROM data',
    );
    final resultMap = <String, int>{};
    for (final map in maps) {
      final rawTimes = map['notificationTimes'] as String?;
      final count = (rawTimes == null || rawTimes.trim().isEmpty)
          ? 0
          : rawTimes.split(',').where((e) => e.trim().isNotEmpty).length;
      final itemId = (map['id'] as num).toInt();
      resultMap[map['title'] as String] = (itemId * 100 + count) & 0x7FFFFFFF;
    }
    return resultMap;
  }

  Future<void> ensureWeekdaysColumn() async {
    final db = await initDb();
    await _ensureWeekdaysColumnOnce(db);
  }
}
