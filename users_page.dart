import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final Color mainColor = const Color(0xFF120044);

  final TextEditingController searchController = TextEditingController();

  String searchText = '';

  // ============================================================
  // CLOUDINARY DELETE ENDPOINT
  // ============================================================
  //
  // IMPORTANT:
  // Do NOT put your Cloudinary API secret inside Flutter.
  //
  // Later replace this with your secure backend endpoint.
  //
  // Example:
  // https://your-server.com/delete-cloudinary-image
  //
  static const String cloudinaryDeleteEndpoint = '';

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    searchController.addListener(() {
      setState(() {
        searchText = searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // SEARCH
  // ============================================================

  bool _matchesSearch(Map<String, dynamic> data) {
    if (searchText.isEmpty) {
      return true;
    }

    final name = (data['name'] ?? '').toString().toLowerCase();

    final email = (data['email'] ?? '').toString().toLowerCase();

    final idMember = (data['idMember'] ?? '').toString().toLowerCase();

    final fname = (data['FName'] ?? '').toString().toLowerCase();

    final lname = (data['LName'] ?? '').toString().toLowerCase();

    return name.contains(searchText) ||
        email.contains(searchText) ||
        idMember.contains(searchText) ||
        fname.contains(searchText) ||
        lname.contains(searchText);
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6FA),

      body: Padding(
        padding: const EdgeInsets.all(35),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'Users',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 7),

            Text(
              'Manage TACLUB members',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
            ),

            const SizedBox(height: 25),

            // ==================================================
            // SEARCH BAR
            // ==================================================
            Container(
              height: 52,

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius: BorderRadius.circular(15),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.04),
                    blurRadius: 12,
                  ),
                ],
              ),

              child: TextField(
                controller: searchController,

                decoration: InputDecoration(
                  hintText: 'Search by name, email or member ID...',

                  hintStyle: TextStyle(color: Colors.grey.shade500),

                  prefixIcon: Icon(Icons.search_rounded, color: mainColor),

                  suffixIcon: searchText.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () {
                            searchController.clear();
                          },
                        )
                      : null,

                  border: InputBorder.none,

                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 15,
                    horizontal: 10,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // ==================================================
            // USERS
            // ==================================================
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),

                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error loading users:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    );
                  }

                  final documents = snapshot.data?.docs ?? [];

                  final filteredUsers = documents.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;

                    return _matchesSearch(data);
                  }).toList();

                  if (filteredUsers.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.people_outline_rounded,
                            size: 65,
                            color: Colors.grey.shade400,
                          ),

                          const SizedBox(height: 15),

                          Text(
                            searchText.isEmpty
                                ? 'No users found'
                                : 'No matching users found',

                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: filteredUsers.length,

                    itemBuilder: (context, index) {
                      final doc = filteredUsers[index];

                      final data = doc.data() as Map<String, dynamic>;

                      return _userCard(doc.id, data);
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

  // ============================================================
  // USER CARD
  // ============================================================

  Widget _userCard(String documentId, Map<String, dynamic> data) {
    final name = (data['name'] ?? '').toString();

    final email = (data['email'] ?? '').toString();

    final fname = (data['FName'] ?? '').toString();

    final lname = (data['LName'] ?? '').toString();

    final idMember = (data['idMember'] ?? '').toString();

    final status = (data['status'] ?? '').toString();

    final displayName = name.isEmpty ? '$fname $lname'.trim() : name;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),

      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(.04), blurRadius: 12),
        ],
      ),

      child: Row(
        children: [
          // AVATAR
          Container(
            width: 52,
            height: 52,

            decoration: BoxDecoration(
              color: mainColor.withOpacity(.08),
              shape: BoxShape.circle,
            ),

            child: Icon(Icons.person_rounded, color: mainColor, size: 27),
          ),

          const SizedBox(width: 18),

          // INFORMATION
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  displayName.isEmpty ? 'Unnamed Member' : displayName,

                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  email.isEmpty ? 'No email' : email,

                  style: TextStyle(
                    color: email.isEmpty
                        ? Colors.orange.shade700
                        : Colors.grey.shade600,
                    fontSize: 13,
                  ),
                ),

                if (idMember.isNotEmpty) ...[
                  const SizedBox(height: 4),

                  Text(
                    'ID: $idMember',

                    style: TextStyle(
                      color: mainColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),

          // STATUS
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),

            decoration: BoxDecoration(
              color: Colors.green.withOpacity(.08),

              borderRadius: BorderRadius.circular(20),
            ),

            child: Text(
              status.isEmpty ? 'Member' : status,

              style: const TextStyle(
                color: Colors.green,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(width: 10),

          // VIEW
          IconButton(
            tooltip: 'View member',

            icon: Icon(Icons.visibility_rounded, color: mainColor),

            onPressed: () {
              _showUserDetails(documentId, data);
            },
          ),

          // EDIT
          IconButton(
            tooltip: 'Edit member',

            icon: const Icon(Icons.edit_rounded, color: Colors.blue),

            onPressed: () {
              _editUser(documentId, data);
            },
          ),

          // DELETE
          IconButton(
            tooltip: 'Delete member',

            icon: const Icon(Icons.delete_rounded, color: Colors.red),

            onPressed: () {
              _confirmDeleteUser(documentId, data);
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DELETE CONFIRMATION
  // ============================================================

  void _confirmDeleteUser(String documentId, Map<String, dynamic> data) {
    final name = (data['name'] ?? '').toString().trim();

    final email = (data['email'] ?? '').toString().trim();

    showDialog(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),

          title: const Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.red),

              SizedBox(width: 10),

              Text('Delete Member?'),
            ],
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min,

            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                name.isEmpty ? 'Unnamed Member' : name,

                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),

              if (email.isNotEmpty) ...[
                const SizedBox(height: 4),

                Text(email, style: TextStyle(color: Colors.grey.shade600)),
              ],

              const SizedBox(height: 18),

              const Text(
                'This action will permanently delete the member from Firebase and the Student Card from Cloudinary.',

                style: TextStyle(fontSize: 14),
              ),

              const SizedBox(height: 12),

              const Text(
                'This action cannot be undone.',

                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },

              child: const Text('Cancel'),
            ),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),

              icon: const Icon(Icons.delete_rounded),

              label: const Text('Delete'),

              onPressed: () async {
                Navigator.pop(dialogContext);

                await _deleteUser(documentId, data);
              },
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // DELETE USER
  // ============================================================

  Future<void> _deleteUser(String documentId, Map<String, dynamic> data) async {
    try {
      final publicId = data['studentcard_public_id']?.toString().trim() ?? '';

      // ========================================================
      // DELETE CLOUDINARY IMAGE
      // ========================================================

      if (publicId.isNotEmpty && cloudinaryDeleteEndpoint.isNotEmpty) {
        await _deleteCloudinaryImage(publicId);
      }

      // ========================================================
      // DELETE FIRESTORE USER
      // ========================================================

      await FirebaseFirestore.instance
          .collection('users')
          .doc(documentId)
          .delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,

          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),

              SizedBox(width: 10),

              Text('Member deleted successfully'),
            ],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,

          content: Text('Error deleting member: $e'),
        ),
      );
    }
  }

  // ============================================================
  // DELETE CLOUDINARY IMAGE
  // ============================================================

  Future<void> _deleteCloudinaryImage(String publicId) async {
    final response = await http.post(
      Uri.parse(cloudinaryDeleteEndpoint),

      headers: {'Content-Type': 'application/json'},

      body: jsonEncode({'public_id': publicId}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Cloudinary deletion failed: '
        '${response.statusCode}',
      );
    }
  }

  // ============================================================
  // USER DETAILS
  // ============================================================

  void _showUserDetails(String documentId, Map<String, dynamic> data) {
    showDialog(
      context: context,

      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),

          child: Container(
            width: 650,

            constraints: const BoxConstraints(maxHeight: 750),

            padding: const EdgeInsets.all(30),

            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  // HEADER
                  Row(
                    children: [
                      Icon(Icons.person_rounded, color: mainColor, size: 30),

                      const SizedBox(width: 12),

                      const Text(
                        'Member Information',

                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Spacer(),

                      IconButton(
                        icon: const Icon(Icons.close),

                        onPressed: () {
                          Navigator.pop(context);
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  _infoRow('Name', data['name']),

                  _infoRow('First Name', data['FName']),

                  _infoRow('Last Name', data['LName']),

                  _infoRow('Email', data['email']),

                  _infoRow('Member ID', data['idMember']),

                  _infoRow('Phone', data['phone']),

                  _infoRow('Birthday', data['BirthDate']),

                  _infoRow('Major', data['major']),

                  _infoRow('Institution', data['institution']),

                  _infoRow('Event', data['event']),

                  _infoRow('Level', data['level']),

                  _infoRow('Talent', data['talent']),

                  _infoRow('Talent Club', data['talent_club']),

                  _infoRow('Status', data['status']),

                  const SizedBox(height: 20),

                  // STUDENT CARD
                  _studentCardButton(data),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,

                    children: [
                      // DELETE
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,

                          side: const BorderSide(color: Colors.red),
                        ),

                        onPressed: () {
                          Navigator.pop(context);

                          _confirmDeleteUser(documentId, data);
                        },

                        icon: const Icon(Icons.delete_rounded),

                        label: const Text('Delete'),
                      ),

                      const SizedBox(width: 10),

                      // EDIT
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: mainColor,
                          foregroundColor: Colors.white,

                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),

                        onPressed: () {
                          Navigator.pop(context);

                          _editUser(documentId, data);
                        },

                        icon: const Icon(Icons.edit_rounded),

                        label: const Text('Edit Member'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // INFORMATION ROW
  // ============================================================

  Widget _infoRow(String title, dynamic value) {
    final text = value?.toString().trim() ?? '';

    final bool isEmpty = text.isEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),

      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),

      decoration: BoxDecoration(
        color: isEmpty ? Colors.orange.withOpacity(.10) : Colors.transparent,

        borderRadius: BorderRadius.circular(10),

        border: isEmpty
            ? Border.all(color: Colors.orange.withOpacity(.35))
            : null,
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          SizedBox(
            width: 125,

            child: Text(
              title,

              style: TextStyle(
                color: isEmpty ? Colors.orange.shade800 : Colors.grey.shade600,

                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            child: Text(
              isEmpty ? 'Missing information' : text,

              style: TextStyle(
                color: isEmpty ? Colors.orange.shade800 : Colors.black,

                fontWeight: isEmpty ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),

          if (isEmpty)
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange,
              size: 20,
            ),
        ],
      ),
    );
  }

  // ============================================================
  // STUDENT CARD BUTTON
  // ============================================================

  Widget _studentCardButton(Map<String, dynamic> data) {
    final studentCard = data['studentcard']?.toString().trim() ?? '';

    if (studentCard.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(.10),

          borderRadius: BorderRadius.circular(15),

          border: Border.all(color: Colors.orange.withOpacity(.30)),
        ),

        child: Row(
          children: [
            const Icon(Icons.badge_outlined, color: Colors.orange),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                'Student Card not available',

                style: TextStyle(
                  color: Colors.orange.shade800,

                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const Icon(Icons.warning_amber_rounded, color: Colors.orange),
          ],
        ),
      );
    }

    return InkWell(
      borderRadius: BorderRadius.circular(15),

      onTap: () {
        _showStudentCard(studentCard);
      },

      child: Container(
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          color: mainColor.withOpacity(.06),

          borderRadius: BorderRadius.circular(15),

          border: Border.all(color: mainColor.withOpacity(.12)),
        ),

        child: Row(
          children: [
            Icon(Icons.badge_rounded, color: mainColor, size: 28),

            const SizedBox(width: 14),

            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    'Student Card',

                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),

                  SizedBox(height: 3),

                  Text(
                    'Click to view the student card',

                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),

            Icon(Icons.open_in_new_rounded, color: mainColor),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SHOW STUDENT CARD
  // ============================================================

  void _showStudentCard(String imageUrl) {
    showDialog(
      context: context,

      builder: (context) {
        return Dialog(
          backgroundColor: Colors.black,

          insetPadding: const EdgeInsets.all(30),

          child: Stack(
            children: [
              InteractiveViewer(
                minScale: .5,
                maxScale: 5,

                child: Image.network(
                  imageUrl,

                  fit: BoxFit.contain,

                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      width: 500,
                      height: 400,

                      child: Center(
                        child: Text(
                          'Unable to load student card',

                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    );
                  },

                  loadingBuilder: (context, child, progress) {
                    if (progress == null) {
                      return child;
                    }

                    return const SizedBox(
                      width: 500,
                      height: 400,

                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                ),
              ),

              Positioned(
                top: 10,
                right: 10,

                child: IconButton(
                  style: IconButton.styleFrom(backgroundColor: Colors.black54),

                  icon: const Icon(Icons.close, color: Colors.white),

                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // EDIT USER
  // ============================================================

  void _editUser(String documentId, Map<String, dynamic> data) {
    final nameController = TextEditingController(
      text: data['name']?.toString() ?? '',
    );

    final fnameController = TextEditingController(
      text: data['FName']?.toString() ?? '',
    );

    final lnameController = TextEditingController(
      text: data['LName']?.toString() ?? '',
    );

    final birthdayController = TextEditingController(
      text: data['BirthDate']?.toString() ?? '',
    );

    final emailController = TextEditingController(
      text: data['email']?.toString() ?? '',
    );

    final phoneController = TextEditingController(
      text: data['phone']?.toString() ?? '',
    );

    final majorController = TextEditingController(
      text: data['major']?.toString() ?? '',
    );

    final institutionController = TextEditingController(
      text: data['institution']?.toString() ?? '',
    );

    final levelController = TextEditingController(
      text: data['level']?.toString() ?? '',
    );

    final talentController = TextEditingController(
      text: data['talent']?.toString() ?? '',
    );

    final talentClubController = TextEditingController(
      text: data['talent_club']?.toString() ?? '',
    );

    final idMemberController = TextEditingController(
      text: data['idMember']?.toString() ?? '',
    );

    showDialog(
      context: context,

      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),

          child: Container(
            width: 650,

            constraints: const BoxConstraints(maxHeight: 800),

            padding: const EdgeInsets.all(30),

            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    'Edit Member',

                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 25),

                  _editField('Name', nameController),

                  _editField('First Name', fnameController),

                  _editField('Last Name', lnameController),

                  _editField('Birthday', birthdayController),

                  _editField('Email', emailController),

                  _editField('Member ID', idMemberController),

                  _editField('Phone', phoneController),

                  _editField('Major', majorController),

                  _editField('Institution', institutionController),

                  _editField('Level', levelController),

                  _editField('Talent', talentController),

                  _editField('Talent Club', talentClubController),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,

                    children: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },

                        child: const Text('Cancel'),
                      ),

                      const SizedBox(width: 10),

                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: mainColor,

                          foregroundColor: Colors.white,

                          padding: const EdgeInsets.symmetric(
                            horizontal: 25,
                            vertical: 14,
                          ),
                        ),

                        onPressed: () async {
                          try {
                            await FirebaseFirestore.instance
                                .collection('users')
                                .doc(documentId)
                                .update({
                                  'name': nameController.text.trim(),

                                  'FName': fnameController.text.trim(),

                                  'LName': lnameController.text.trim(),

                                  'BirthDate': birthdayController.text.trim(),

                                  'email': emailController.text.trim(),

                                  'idMember': idMemberController.text.trim(),

                                  'phone': phoneController.text.trim(),

                                  'major': majorController.text.trim(),

                                  'institution': institutionController.text
                                      .trim(),

                                  'level': levelController.text.trim(),

                                  'talent': talentController.text.trim(),

                                  'talent_club': talentClubController.text
                                      .trim(),

                                  'updatedAt': FieldValue.serverTimestamp(),
                                });

                            if (!context.mounted) {
                              return;
                            }

                            Navigator.pop(context);

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: Colors.green,

                                content: Text('Member updated successfully'),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.red,

                                content: Text('Error updating member: $e'),
                              ),
                            );
                          }
                        },

                        child: const Text('Save Changes'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // EDIT FIELD
  // ============================================================

  Widget _editField(String label, TextEditingController controller) {
    final bool isEmpty = controller.text.trim().isEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),

      child: TextField(
        controller: controller,

        onChanged: (_) {
          setState(() {});
        },

        decoration: InputDecoration(
          labelText: label,

          labelStyle: TextStyle(color: isEmpty ? Colors.orange.shade800 : null),

          filled: true,

          fillColor: isEmpty ? Colors.orange.withOpacity(.08) : Colors.white,

          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),

            borderSide: BorderSide(
              color: isEmpty ? Colors.orange : Colors.grey.shade300,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),

            borderSide: BorderSide(
              color: isEmpty ? Colors.orange : mainColor,
              width: 2,
            ),
          ),

          suffixIcon: isEmpty
              ? const Icon(Icons.warning_amber_rounded, color: Colors.orange)
              : null,
        ),
      ),
    );
  }
}
