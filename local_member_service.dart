import 'dart:io';

import 'package:http/http.dart' as http;

class LocalMemberService {
  // =========================================================
  // GET DESKTOP PATH
  // =========================================================

  static Directory getDesktopDirectory() {
    final String? userProfile =
        Platform.environment['USERPROFILE'];

    if (userProfile == null || userProfile.isEmpty) {
      throw Exception(
        'Unable to find Windows user profile.',
      );
    }

    return Directory(
      '$userProfile\\Desktop',
    );
  }

  // =========================================================
  // GET TACLUB DIRECTORY
  // =========================================================

  static Future<Directory> getTaclubDirectory() async {
    final Directory desktop =
        getDesktopDirectory();

    final Directory taclubDirectory =
        Directory(
      '${desktop.path}\\TACLUB',
    );

    if (!await taclubDirectory.exists()) {
      await taclubDirectory.create(
        recursive: true,
      );
    }

    return taclubDirectory;
  }

  // =========================================================
  // GET LOCAL MEMBER DATA DIRECTORY
  // =========================================================

  static Future<Directory>
      getLocalMemberDataDirectory() async {
    final Directory taclub =
        await getTaclubDirectory();

    final Directory localDirectory =
        Directory(
      '${taclub.path}\\Local Member Data',
    );

    if (!await localDirectory.exists()) {
      await localDirectory.create(
        recursive: true,
      );
    }

    return localDirectory;
  }

  // =========================================================
  // CLEAN FILE NAME
  // =========================================================

  static String cleanFileName(
    String value,
  ) {
    String result = value.trim();

    if (result.isEmpty) {
      return 'Unknown';
    }

    // Windows does not allow these characters
    result = result.replaceAll(
      RegExp(r'[<>:"/\\|?*]'),
      '_',
    );

    result = result.replaceAll(
      RegExp(r'\s+'),
      '_',
    );

    return result;
  }

  // =========================================================
  // SAVE MEMBER LOCALLY
  // =========================================================

  static Future<void> saveMemberLocally(
    Map<String, dynamic> data,
  ) async {
    try {
      // -------------------------------------------------------
      // MEMBER NAME
      // -------------------------------------------------------

      final String name =
          cleanFileName(
        (data['name'] ?? 'Unknown')
            .toString(),
      );

      // -------------------------------------------------------
      // MEMBER ID
      // -------------------------------------------------------

      String memberId =
          cleanFileName(
        (data['memberId'] ?? '')
            .toString(),
      );

      if (memberId.isEmpty ||
          memberId == 'Unknown') {
        memberId = 'NoID';
      }

      // -------------------------------------------------------
      // LOCAL MEMBER DIRECTORY
      // -------------------------------------------------------

      final Directory localData =
          await getLocalMemberDataDirectory();

      // -------------------------------------------------------
      // MEMBER DIRECTORY
      // -------------------------------------------------------

      final Directory memberDirectory =
          Directory(
        '${localData.path}\\$name',
      );

      if (!await memberDirectory.exists()) {
        await memberDirectory.create(
          recursive: true,
        );
      }

      // -------------------------------------------------------
      // TXT FILE
      // -------------------------------------------------------

      final File txtFile = File(
        '${memberDirectory.path}\\${name}_$memberId.txt',
      );

      final String text =
          _createMemberText(data);

      await txtFile.writeAsString(
        text,
        flush: true,
      );

      // -------------------------------------------------------
      // STUDENT CARD
      // -------------------------------------------------------

      final String studentCard =
          (data['studentcard'] ?? '')
              .toString()
              .trim();

      if (studentCard.isNotEmpty) {
        await _downloadStudentCard(
          studentCard,
          memberDirectory,
          '${name}_${memberId}_studentcard.jpg',
        );
      }
    } catch (e) {
      throw Exception(
        'Failed to save member locally: $e',
      );
    }
  }

  // =========================================================
  // CREATE TXT CONTENT
  // =========================================================

  static String _createMemberText(
    Map<String, dynamic> data,
  ) {
    final StringBuffer buffer =
        StringBuffer();

    buffer.writeln(
      '========================================',
    );

    buffer.writeln(
      '              TACLUB MEMBER',
    );

    buffer.writeln(
      '========================================',
    );

    buffer.writeln();

    _writeField(
      buffer,
      'Full Name',
      data['name'],
    );

    _writeField(
      buffer,
      'First Name',
      data['FName'],
    );

    _writeField(
      buffer,
      'Last Name',
      data['LName'],
    );

    _writeField(
      buffer,
      'Birth Date',
      data['BirthDate'],
    );

    _writeField(
      buffer,
      'Email',
      data['email'],
    );

    _writeField(
      buffer,
      'Phone',
      data['phone'],
    );

    _writeField(
      buffer,
      'Major',
      data['major'],
    );

    _writeField(
      buffer,
      'Institution',
      data['institution'],
    );

    _writeField(
      buffer,
      'Event',
      data['event'],
    );

    _writeField(
      buffer,
      'Level',
      data['level'],
    );

    _writeField(
      buffer,
      'Talent',
      data['talent'],
    );

    _writeField(
      buffer,
      'Talent Club',
      data['talent_club'],
    );

    _writeField(
      buffer,
      'Member ID',
      data['memberId'],
    );

    _writeField(
      buffer,
      'Member Position',
      data['memberPosition'],
    );

    _writeField(
      buffer,
      'Status',
      data['status'],
    );

    buffer.writeln();

    buffer.writeln(
      '========================================',
    );

    return buffer.toString();
  }

  // =========================================================
  // WRITE FIELD
  // =========================================================

  static void _writeField(
    StringBuffer buffer,
    String title,
    dynamic value,
  ) {
    final String text =
        value?.toString() ?? '';

    buffer.writeln(
      '$title: ${text.isEmpty ? '—' : text}',
    );
  }

  // =========================================================
  // DOWNLOAD STUDENT CARD
  // =========================================================

  static Future<void> _downloadStudentCard(
    String url,
    Directory memberDirectory,
    String fileName,
  ) async {
    final response =
        await http.get(
      Uri.parse(url),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Unable to download student card. '
        'HTTP ${response.statusCode}',
      );
    }

    final File imageFile = File(
      '${memberDirectory.path}\\$fileName',
    );

    await imageFile.writeAsBytes(
      response.bodyBytes,
      flush: true,
    );
  }

  // =========================================================
  // GET ALL LOCAL MEMBERS
  // =========================================================

  static Future<List<Directory>>
      getLocalMembers() async {
    final Directory directory =
        await getLocalMemberDataDirectory();

    if (!await directory.exists()) {
      return [];
    }

    final List<FileSystemEntity>
        entities =
        await directory.list().toList();

    final List<Directory> members = [];

    for (final entity in entities) {
      if (entity is Directory) {
        members.add(entity);
      }
    }

    members.sort(
      (a, b) => a.path
          .toLowerCase()
          .compareTo(
            b.path.toLowerCase(),
          ),
    );

    return members;
  }

  // =========================================================
  // GET MEMBER TXT
  // =========================================================

  static Future<File?> getMemberTxtFile(
    Directory memberDirectory,
  ) async {
    final List<FileSystemEntity>
        entities =
        await memberDirectory
            .list()
            .toList();

    for (final entity in entities) {
      if (entity is File &&
          entity.path
              .toLowerCase()
              .endsWith('.txt')) {
        return entity;
      }
    }

    return null;
  }

  // =========================================================
  // GET MEMBER STUDENT CARD
  // =========================================================

  static Future<File?> getStudentCardFile(
    Directory memberDirectory,
  ) async {
    final List<FileSystemEntity>
        entities =
        await memberDirectory
            .list()
            .toList();

    for (final entity in entities) {
      if (entity is File &&
          entity.path
              .toLowerCase()
              .contains(
                'studentcard',
              )) {
        return entity;
      }
    }

    return null;
  }
}