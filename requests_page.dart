import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RequestsPage extends StatefulWidget {
  const RequestsPage({super.key});

  @override
  State<RequestsPage> createState() => _RequestsPageState();
}

class _RequestsPageState extends State<RequestsPage> {
  final Color mainColor = const Color(0xFF120044);

  String searchQuery = '';
  bool isProcessing = false;

  // ============================================================
  // STUDENT CARD URL
  // ============================================================

  String? _getStudentCardUrl(dynamic value) {
    if (value == null) {
      return null;
    }

    // If Cloudinary data is already a String
    if (value is String) {
      if (value.trim().isEmpty) {
        return null;
      }

      return value.trim();
    }

    // If Cloudinary data is a Map
    if (value is Map) {
      final url = value['url'];

      if (url is String && url.trim().isNotEmpty) {
        return url.trim();
      }
    }

    return null;
  }

  // ============================================================
  // CLOUDINARY PUBLIC ID
  // ============================================================

  String? _getStudentCardPublicId(dynamic value) {
    if (value is Map) {
      final publicId = value['public_id'];

      if (publicId is String &&
          publicId.trim().isNotEmpty) {
        return publicId.trim();
      }
    }

    return null;
  }

  // ============================================================
  // LOCAL MEMBER DIRECTORY
  //
  // Desktop/TACLUB/Local Member Data
  // ============================================================

  Future<Directory> _getLocalMemberDirectory() async {
    final home = Platform.environment['USERPROFILE'];

    if (home == null || home.isEmpty) {
      throw Exception(
        'Unable to find Windows user directory.',
      );
    }

    final desktop = Directory(
      '$home${Platform.pathSeparator}Desktop',
    );

    final taclub = Directory(
      '${desktop.path}'
      '${Platform.pathSeparator}'
      'TACLUB',
    );

    final localMemberData = Directory(
      '${taclub.path}'
      '${Platform.pathSeparator}'
      'Local Member Data',
    );

    if (!await localMemberData.exists()) {
      await localMemberData.create(
        recursive: true,
      );
    }

    return localMemberData;
  }

  // ============================================================
  // SAFE FILE NAME
  // ============================================================

  String _safeFileName(String value) {
    return value
        .replaceAll(
          RegExp(r'[<>:"/\\|?*]'),
          '_',
        )
        .replaceAll(
          RegExp(r'\s+'),
          '_',
        )
        .trim();
  }

  // ============================================================
  // IMAGE EXTENSION
  // ============================================================

  String _getImageExtension(String url) {
    final lower = url.toLowerCase();

    if (lower.contains('.png')) {
      return '.png';
    }

    if (lower.contains('.webp')) {
      return '.webp';
    }

    if (lower.contains('.jpeg') ||
        lower.contains('.jpg')) {
      return '.jpg';
    }

    return '.jpg';
  }

  // ============================================================
  // DOWNLOAD STUDENT CARD
  // ============================================================

  Future<String?> _downloadStudentCard({
    required String? studentCardUrl,
    required Directory memberDirectory,
    required String fileName,
  }) async {
    if (studentCardUrl == null ||
        studentCardUrl.trim().isEmpty) {
      return null;
    }

    try {
      final uri = Uri.parse(studentCardUrl);

      if (uri.scheme != 'http' &&
          uri.scheme != 'https') {
        throw Exception(
          'Invalid student card URL.',
        );
      }

      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception(
          'Student card download failed: '
          'HTTP ${response.statusCode}',
        );
      }

      final extension =
          _getImageExtension(studentCardUrl);

      final imageFile = File(
        '${memberDirectory.path}'
        '${Platform.pathSeparator}'
        '${fileName}_studentcard$extension',
      );

      await imageFile.writeAsBytes(
        response.bodyBytes,
        flush: true,
      );

      return imageFile.path;
    } catch (e) {
      debugPrint(
        'Student card download error: $e',
      );

      return null;
    }
  }

  // ============================================================
  // SAVE MEMBER LOCALLY
  // ============================================================

  Future<void> _saveMemberLocally(
    Map<String, dynamic> data,
  ) async {
    try {
      final root =
          await _getLocalMemberDirectory();

      final fullName =
          (data['name'] ?? 'Unknown Member')
              .toString()
              .trim();

      final memberId =
          (
            data['idMember'] ??
            data['memberId'] ??
            data['id'] ??
            data['email'] ??
            'unknown'
          )
              .toString()
              .trim();

      final safeName = _safeFileName(
        fullName.isEmpty
            ? 'Unknown_Member'
            : fullName,
      );

      final safeId = _safeFileName(
        memberId.isEmpty
            ? 'unknown'
            : memberId,
      );

      // ========================================================
      // MEMBER FOLDER
      // ========================================================

      final memberDirectory = Directory(
        '${root.path}'
        '${Platform.pathSeparator}'
        '$safeName',
      );

      if (!await memberDirectory.exists()) {
        await memberDirectory.create(
          recursive: true,
        );
      }

      final baseFileName =
          '${safeName}_$safeId';

      // ========================================================
      // STUDENT CARD
      // ========================================================

      final studentCardUrl =
          _getStudentCardUrl(
        data['studentcard'],
      );

      final studentCardPublicId =
          _getStudentCardPublicId(
        data['studentcard'],
      );

      String? localStudentCardPath;

      if (studentCardUrl != null) {
        localStudentCardPath =
            await _downloadStudentCard(
          studentCardUrl: studentCardUrl,
          memberDirectory: memberDirectory,
          fileName: baseFileName,
        );
      }

      // ========================================================
      // TXT FILE
      // ========================================================

      final txtFile = File(
        '${memberDirectory.path}'
        '${Platform.pathSeparator}'
        '$baseFileName.txt',
      );

      final buffer = StringBuffer();

      buffer.writeln(
        '========================================',
      );

      buffer.writeln(
        'TACLUB - LOCAL MEMBER DATA',
      );

      buffer.writeln(
        '========================================',
      );

      buffer.writeln();

      buffer.writeln(
        'Full Name: ${data['name'] ?? ''}',
      );

      buffer.writeln(
        'First Name: ${data['FName'] ?? ''}',
      );

      buffer.writeln(
        'Last Name: ${data['LName'] ?? ''}',
      );

      buffer.writeln(
        'Birthday: '
        '${data['BirthDate'] ?? data['birthday'] ?? ''}',
      );

      buffer.writeln(
        'Email: ${data['email'] ?? ''}',
      );

      buffer.writeln(
        'Member ID: '
        '${data['idMember'] ?? data['memberId'] ?? ''}',
      );

      buffer.writeln(
        'Phone: ${data['phone'] ?? ''}',
      );

      buffer.writeln(
        'Major: ${data['major'] ?? ''}',
      );

      buffer.writeln(
        'Institution: ${data['institution'] ?? ''}',
      );

      buffer.writeln(
        'Event: ${data['event'] ?? ''}',
      );

      buffer.writeln(
        'Level: ${data['level'] ?? ''}',
      );

      buffer.writeln(
        'Talent: ${data['talent'] ?? ''}',
      );

      buffer.writeln(
        'Talent Club: ${data['talent_club'] ?? ''}',
      );

      buffer.writeln(
        'Member Position: '
        '${data['memberPosition'] ?? 'Club Member'}',
      );

      buffer.writeln(
        'Status: ${data['status'] ?? ''}',
      );

      buffer.writeln();

      buffer.writeln(
        '----------------------------------------',
      );

      buffer.writeln(
        'STUDENT CARD',
      );

      buffer.writeln(
        '----------------------------------------',
      );

      buffer.writeln(
        'Cloudinary URL: '
        '${studentCardUrl ?? 'Not available'}',
      );

      buffer.writeln(
        'Cloudinary Public ID: '
        '${studentCardPublicId ?? 'Not available'}',
      );

      buffer.writeln(
        'Local Student Card: '
        '${localStudentCardPath ?? 'Not downloaded'}',
      );

      buffer.writeln();

      buffer.writeln(
        '========================================',
      );

      buffer.writeln(
        'END OF MEMBER DATA',
      );

      buffer.writeln(
        '========================================',
      );

      await txtFile.writeAsString(
        buffer.toString(),
        encoding: utf8,
        flush: true,
      );

      debugPrint(
        'Member saved locally: '
        '${memberDirectory.path}',
      );
    } catch (e) {
      throw Exception(
        'Failed to save member locally: $e',
      );
    }
  }

  // ============================================================
  // ACCEPT REQUEST
  //
  // IMPORTANT:
  //
  // DO NOT CREATE users HERE.
  //
  // DO NOT DELETE requests HERE.
  //
  // PasswordPage needs the request document.
  //
  // Only:
  //
  // pending -> accepted
  //
  // ============================================================

  Future<void> _acceptRequest(
    QueryDocumentSnapshot request,
  ) async {
    if (isProcessing) return;

    setState(() {
      isProcessing = true;
    });

    try {
      final data =
          request.data()
              as Map<String, dynamic>;

      // ========================================================
      // UPDATE REQUEST STATUS
      // ========================================================

      await FirebaseFirestore.instance
          .collection('requests')
          .doc(request.id)
          .update({
        'status': 'accepted',
        'acceptedAt':
            FieldValue.serverTimestamp(),
      });

      // ========================================================
      // SAVE LOCAL COPY
      // ========================================================

      final localData =
          Map<String, dynamic>.from(data);

      localData['status'] = 'accepted';

      await _saveMemberLocally(
        localData,
      );

      // ========================================================
      // DO NOT DELETE REQUEST
      //
      // DO NOT CREATE USERS
      //
      // PasswordPage will do that after the user
      // creates the password.
      // ========================================================

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Member accepted successfully. '
            'The member can now create the password.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      debugPrint(
        'Accept request error: $e',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Error: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isProcessing = false;
        });
      }
    }
  }

  // ============================================================
  // CONFIRM ACCEPT
  // ============================================================

  void _confirmAccept(
    QueryDocumentSnapshot request,
  ) {
    final data =
        request.data()
            as Map<String, dynamic>;

    final name =
        (data['name'] ?? 'this user')
            .toString();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Accept Member',
          ),
          content: Text(
            'Accept $name as a club member?\n\n'
            'The request will be marked as accepted '
            'and a local copy will be created.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Cancel',
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);

                _acceptRequest(
                  request,
                );
              },
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.green,
                foregroundColor:
                    Colors.white,
              ),
              child: const Text(
                'Accept',
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // REQUEST CARD
  // ============================================================

  Widget _requestCard(
    QueryDocumentSnapshot request,
  ) {
    final data =
        request.data()
            as Map<String, dynamic>;

    final name =
        (data['name'] ?? 'Unknown')
            .toString();

    final email =
        (data['email'] ?? '')
            .toString();

    final phone =
        (data['phone'] ?? '')
            .toString();

    final major =
        (data['major'] ?? '')
            .toString();

    final institution =
        (data['institution'] ?? '')
            .toString();

    final level =
        (data['level'] ?? '')
            .toString();

    final talent =
        (data['talent'] ?? '')
            .toString();

    final studentCardUrl =
        _getStudentCardUrl(
      data['studentcard'],
    );

    return Container(
      margin:
          const EdgeInsets.only(
        bottom: 18,
      ),
      padding:
          const EdgeInsets.all(22),
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withOpacity(.06),
            blurRadius: 15,
            offset:
                const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          // ======================================================
          // STUDENT CARD
          // ======================================================

          GestureDetector(
            onTap:
                studentCardUrl == null
                    ? null
                    : () {
                        _showStudentCard(
                          studentCardUrl,
                        );
                      },
            child: Container(
              width: 150,
              height: 105,
              decoration:
                  BoxDecoration(
                color:
                    Colors.grey.shade100,
                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
              ),
              clipBehavior:
                  Clip.antiAlias,
              child:
                  studentCardUrl == null
                      ? const Center(
                          child: Icon(
                            Icons
                                .image_not_supported_outlined,
                            size: 35,
                            color:
                                Colors.grey,
                          ),
                        )
                      : Image.network(
                          studentCardUrl,
                          fit: BoxFit.cover,
                          errorBuilder:
                              (
                            context,
                            error,
                            stackTrace,
                          ) {
                            return const Center(
                              child: Icon(
                                Icons
                                    .broken_image,
                                size: 35,
                                color:
                                    Colors.grey,
                              ),
                            );
                          },
                        ),
            ),
          ),

          const SizedBox(width: 22),

          // ======================================================
          // USER INFORMATION
          // ======================================================

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style:
                      const TextStyle(
                    fontSize: 21,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 5,
                ),

                Text(
                  email,
                  style: TextStyle(
                    color:
                        Colors.grey.shade600,
                  ),
                ),

                const SizedBox(
                  height: 18,
                ),

                Wrap(
                  spacing: 25,
                  runSpacing: 12,
                  children: [
                    _infoItem(
                      'Phone',
                      phone,
                    ),
                    _infoItem(
                      'Major',
                      major,
                    ),
                    _infoItem(
                      'Institution',
                      institution,
                    ),
                    _infoItem(
                      'Level',
                      level,
                    ),
                    _infoItem(
                      'Talent',
                      talent,
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 20),

          // ======================================================
          // ACCEPT BUTTON
          // ======================================================

          ElevatedButton.icon(
            onPressed:
                isProcessing
                    ? null
                    : () {
                        _confirmAccept(
                          request,
                        );
                      },
            icon:
                const Icon(
              Icons.check_rounded,
            ),
            label:
                const Text(
              'Accept',
            ),
            style:
                ElevatedButton.styleFrom(
              backgroundColor:
                  Colors.green.shade600,
              foregroundColor:
                  Colors.white,
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 15,
              ),
              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // INFO ITEM
  // ============================================================

  Widget _infoItem(
    String title,
    String value,
  ) {
    return SizedBox(
      width: 180,
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color:
                  Colors.grey.shade500,
            ),
          ),

          const SizedBox(
            height: 3,
          ),

          Text(
            value.isEmpty
                ? '-'
                : value,
            style:
                const TextStyle(
              fontSize: 14,
              fontWeight:
                  FontWeight.w500,
            ),
            overflow:
                TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SHOW STUDENT CARD
  // ============================================================

  void _showStudentCard(
    String url,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor:
              Colors.transparent,
          child: Container(
            constraints:
                const BoxConstraints(
              maxWidth: 900,
              maxHeight: 700,
            ),
            decoration:
                BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(
                20,
              ),
            ),
            clipBehavior:
                Clip.antiAlias,
            child: Stack(
              children: [
                InteractiveViewer(
                  child: Image.network(
                    url,
                    fit: BoxFit.contain,
                    errorBuilder:
                        (
                      context,
                      error,
                      stackTrace,
                    ) {
                      return const Center(
                        child: Padding(
                          padding:
                              EdgeInsets.all(
                            50,
                          ),
                          child: Text(
                            'Unable to load student card.',
                          ),
                        ),
                      );
                    },
                  ),
                ),

                Positioned(
                  top: 10,
                  right: 10,
                  child:
                      IconButton(
                    onPressed: () {
                      Navigator.pop(
                        context,
                      );
                    },
                    icon:
                        const Icon(
                      Icons.close,
                    ),
                    style:
                        IconButton.styleFrom(
                      backgroundColor:
                          Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF7F7FA),
      body: Padding(
        padding:
            const EdgeInsets.all(35),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            // ====================================================
            // TITLE
            // ====================================================

            const Text(
              'Join Requests',
              style: TextStyle(
                fontSize: 32,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 6,
            ),

            Text(
              'Review and accept new club members',
              style: TextStyle(
                color:
                    Colors.grey.shade600,
                fontSize: 15,
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            // ====================================================
            // SEARCH BAR
            // ====================================================

            Container(
              height: 52,
              decoration:
                  BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(
                  14,
                ),
              ),
              child:
                  TextField(
                onChanged:
                    (value) {
                  setState(() {
                    searchQuery =
                        value
                            .toLowerCase();
                  });
                },
                decoration:
                    const InputDecoration(
                  hintText:
                      'Search by name, email or member ID...',
                  prefixIcon:
                      Icon(
                    Icons.search,
                  ),
                  border:
                      InputBorder.none,
                  contentPadding:
                      EdgeInsets
                          .symmetric(
                    vertical: 15,
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            // ====================================================
            // REQUESTS LIST
            // ====================================================

            Expanded(
              child:
                  StreamBuilder<
                      QuerySnapshot>(
                stream:
                    FirebaseFirestore
                        .instance
                        .collection(
                          'requests',
                        )
                        .where(
                          'status',
                          isEqualTo:
                              'pending',
                        )
                        .snapshots(),
                builder:
                    (
                  context,
                  snapshot,
                ) {
                  if (snapshot
                          .connectionState ==
                      ConnectionState
                          .waiting) {
                    return const Center(
                      child:
                          CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error: '
                        '${snapshot.error}',
                      ),
                    );
                  }

                  final docs =
                      snapshot.data
                              ?.docs ??
                          [];

                  final filtered =
                      docs.where(
                    (doc) {
                      final data =
                          doc.data()
                              as Map<
                                  String,
                                  dynamic>;

                      final name =
                          (
                            data['name'] ??
                            ''
                          )
                              .toString()
                              .toLowerCase();

                      final email =
                          (
                            data['email'] ??
                            ''
                          )
                              .toString()
                              .toLowerCase();

                      final memberId =
                          (
                            data[
                                'idMember'] ??
                            data[
                                'memberId'] ??
                            ''
                          )
                              .toString()
                              .toLowerCase();

                      return name.contains(
                            searchQuery,
                          ) ||
                          email.contains(
                            searchQuery,
                          ) ||
                          memberId.contains(
                            searchQuery,
                          );
                    },
                  ).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,
                        children: [
                          Icon(
                            Icons
                                .person_search_rounded,
                            size: 65,
                            color: Colors
                                .grey.shade300,
                          ),

                          const SizedBox(
                            height: 15,
                          ),

                          Text(
                            'No pending requests',
                            style:
                                TextStyle(
                              fontSize: 18,
                              color: Colors
                                  .grey
                                  .shade600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount:
                        filtered.length,
                    itemBuilder:
                        (
                      context,
                      index,
                    ) {
                      return _requestCard(
                        filtered[index],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}