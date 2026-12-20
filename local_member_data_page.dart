import 'dart:io';

import 'package:flutter/material.dart';

import 'local_member_service.dart';

class LocalMemberDataPage extends StatefulWidget {
  const LocalMemberDataPage({
    super.key,
  });

  @override
  State<LocalMemberDataPage> createState() =>
      _LocalMemberDataPageState();
}

class _LocalMemberDataPageState
    extends State<LocalMemberDataPage> {
  final TextEditingController
      searchController =
      TextEditingController();

  final Color mainColor =
      const Color(0xFF120044);

  List<Directory> members = [];

  bool loading = true;

  String search = '';

  @override
  void initState() {
    super.initState();

    loadMembers();
  }

  @override
  void dispose() {
    searchController.dispose();

    super.dispose();
  }

  // =========================================================
  // LOAD MEMBERS
  // =========================================================

  Future<void> loadMembers() async {
    setState(() {
      loading = true;
    });

    try {
      final result =
          await LocalMemberService
              .getLocalMembers();

      if (!mounted) return;

      setState(() {
        members = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            'Error loading local data:\n$e',
          ),
        ),
      );
    }
  }

  // =========================================================
  // FILTER MEMBERS
  // =========================================================

  List<Directory>
      get filteredMembers {
    if (search.trim().isEmpty) {
      return members;
    }

    final String query =
        search.trim().toLowerCase();

    return members.where(
      (member) {
        final String name =
            member.path
                .split(Platform.pathSeparator)
                .last
                .toLowerCase();

        return name.contains(query);
      },
    ).toList();
  }

  // =========================================================
  // OPEN MEMBER
  // =========================================================

  Future<void> openMember(
    Directory member,
  ) async {
    final File? txt =
        await LocalMemberService
            .getMemberTxtFile(
      member,
    );

    final File? studentCard =
        await LocalMemberService
            .getStudentCardFile(
      member,
    );

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return _MemberDialog(
          memberDirectory: member,
          txtFile: txt,
          studentCard: studentCard,
          mainColor: mainColor,
        );
      },
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF5F5F7),
      body: Padding(
        padding:
            const EdgeInsets.all(35),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            // =================================================
            // HEADER
            // =================================================

            const Text(
              'Local Member Data',
              style: TextStyle(
                fontSize: 32,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 7),

            Text(
              'Offline member information stored on this computer',
              style: TextStyle(
                color:
                    Colors.grey.shade600,
                fontSize: 15,
              ),
            ),

            const SizedBox(
              height: 25,
            ),

            // =================================================
            // SEARCH + REFRESH
            // =================================================

            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 52,
                    decoration:
                        BoxDecoration(
                      color:
                          Colors.white,
                      borderRadius:
                          BorderRadius
                              .circular(
                        14,
                      ),
                    ),
                    child:
                        TextField(
                      controller:
                          searchController,
                      onChanged:
                          (value) {
                        setState(() {
                          search =
                              value;
                        });
                      },
                      decoration:
                          InputDecoration(
                        hintText:
                            'Search local members...',
                        prefixIcon:
                            Icon(
                          Icons
                              .search_rounded,
                          color: Colors
                              .grey
                              .shade600,
                        ),
                        border:
                            InputBorder
                                .none,
                        contentPadding:
                            const EdgeInsets
                                .symmetric(
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  width: 12,
                ),

                Container(
                  height: 52,
                  width: 52,
                  decoration:
                      BoxDecoration(
                    color:
                        Colors.white,
                    borderRadius:
                        BorderRadius
                            .circular(
                      14,
                    ),
                  ),
                  child:
                      IconButton(
                    tooltip:
                        'Refresh',
                    onPressed:
                        loadMembers,
                    icon: const Icon(
                      Icons
                          .refresh_rounded,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 25,
            ),

            // =================================================
            // MEMBERS
            // =================================================

            Expanded(
              child: loading
                  ? const Center(
                      child:
                          CircularProgressIndicator(),
                    )
                  : filteredMembers
                          .isEmpty
                      ? _emptyState()
                      : GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent:
                                350,
                            mainAxisExtent:
                                110,
                            crossAxisSpacing:
                                15,
                            mainAxisSpacing:
                                15,
                          ),
                          itemCount:
                              filteredMembers
                                  .length,
                          itemBuilder:
                              (
                            context,
                            index,
                          ) {
                            final member =
                                filteredMembers[
                                    index];

                            return _memberCard(
                              member,
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // MEMBER CARD
  // =========================================================

  Widget _memberCard(
    Directory member,
  ) {
    final String name =
        member.path
            .split(
              Platform.pathSeparator,
            )
            .last;

    return GestureDetector(
      onTap: () {
        openMember(member);
      },
      child: Container(
        padding:
            const EdgeInsets.all(17),
        decoration:
            BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(
            17,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withOpacity(.04),
              blurRadius: 12,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration:
                  BoxDecoration(
                color: mainColor
                    .withOpacity(.08),
                borderRadius:
                    BorderRadius.circular(
                  15,
                ),
              ),
              child: Icon(
                Icons
                    .folder_rounded,
                color: mainColor,
                size: 29,
              ),
            ),

            const SizedBox(
              width: 14,
            ),

            Expanded(
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment
                        .center,
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow:
                        TextOverflow
                            .ellipsis,
                    style:
                        const TextStyle(
                      fontSize: 16,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 5,
                  ),

                  Text(
                    'Local member folder',
                    style:
                        TextStyle(
                      fontSize: 12,
                      color: Colors
                          .grey
                          .shade600,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons
                  .arrow_forward_ios_rounded,
              size: 16,
              color:
                  Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment:
            MainAxisAlignment.center,
        children: [
          Icon(
            Icons
                .folder_open_rounded,
            size: 65,
            color:
                Colors.grey.shade400,
          ),

          const SizedBox(
            height: 15,
          ),

          const Text(
            'No local members found',
            style: TextStyle(
              fontSize: 17,
              fontWeight:
                  FontWeight.w600,
            ),
          ),

          const SizedBox(
            height: 7,
          ),

          Text(
            search.isEmpty
                ? 'Accepted members will appear here.'
                : 'No member matches your search.',
            style: TextStyle(
              color:
                  Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// MEMBER DIALOG
// =============================================================

class _MemberDialog extends StatefulWidget {
  final Directory memberDirectory;

  final File? txtFile;

  final File? studentCard;

  final Color mainColor;

  const _MemberDialog({
    required this.memberDirectory,
    required this.txtFile,
    required this.studentCard,
    required this.mainColor,
  });

  @override
  State<_MemberDialog> createState() =>
      _MemberDialogState();
}

class _MemberDialogState
    extends State<_MemberDialog> {
  String text = '';

  bool loading = true;

  @override
  void initState() {
    super.initState();

    loadText();
  }

  Future<void> loadText() async {
    if (widget.txtFile != null) {
      try {
        final result =
            await widget.txtFile!
                .readAsString();

        if (!mounted) return;

        setState(() {
          text = result;
          loading = false;
        });

        return;
      } catch (_) {}
    }

    if (!mounted) return;

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Dialog(
      backgroundColor: Colors.white,
      shape:
          RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(
          22,
        ),
      ),
      child: SizedBox(
        width: 850,
        height: 700,
        child: Padding(
          padding:
              const EdgeInsets.all(25),
          child: Column(
            children: [
              // =================================================
              // HEADER
              // =================================================

              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration:
                        BoxDecoration(
                      color: widget
                          .mainColor
                          .withOpacity(.08),
                      borderRadius:
                          BorderRadius
                              .circular(
                        14,
                      ),
                    ),
                    child: Icon(
                      Icons
                          .person_rounded,
                      color:
                          widget.mainColor,
                    ),
                  ),

                  const SizedBox(
                    width: 12,
                  ),

                  Expanded(
                    child: Text(
                      widget
                          .memberDirectory
                          .path
                          .split(
                            Platform
                                .pathSeparator,
                          )
                          .last,
                      style:
                          const TextStyle(
                        fontSize: 23,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),

                  IconButton(
                    onPressed: () {
                      Navigator.pop(
                        context,
                      );
                    },
                    icon: const Icon(
                      Icons.close,
                    ),
                  ),
                ],
              ),

              const SizedBox(
                height: 15,
              ),

              const Divider(),

              const SizedBox(
                height: 15,
              ),

              Expanded(
                child: Row(
                  crossAxisAlignment:
                      CrossAxisAlignment
                          .stretch,
                  children: [
                    // =================================================
                    // TXT
                    // =================================================

                    Expanded(
                      child:
                          Container(
                        padding:
                            const EdgeInsets
                                .all(
                          18,
                        ),
                        decoration:
                            BoxDecoration(
                          color:
                              const Color(
                            0xFFF7F7F9,
                          ),
                          borderRadius:
                              BorderRadius
                                  .circular(
                            15,
                          ),
                        ),
                        child:
                            loading
                                ? const Center(
                                    child:
                                        CircularProgressIndicator(),
                                  )
                                : SingleChildScrollView(
                                    child:
                                        SelectableText(
                                      text.isEmpty
                                          ? 'No information available.'
                                          : text,
                                      style:
                                          const TextStyle(
                                        fontSize:
                                            14,
                                        height:
                                            1.6,
                                      ),
                                    ),
                                  ),
                      ),
                    ),

                    const SizedBox(
                      width: 20,
                    ),

                    // =================================================
                    // STUDENT CARD
                    // =================================================

                    Expanded(
                      child:
                          Container(
                        decoration:
                            BoxDecoration(
                          color:
                              const Color(
                            0xFFF7F7F9,
                          ),
                          borderRadius:
                              BorderRadius
                                  .circular(
                            15,
                          ),
                        ),
                        clipBehavior:
                            Clip.antiAlias,
                        child:
                            widget.studentCard !=
                                    null
                                ? InteractiveViewer(
                                    child:
                                        Image.file(
                                      widget
                                          .studentCard!,
                                      fit: BoxFit
                                          .contain,
                                    ),
                                  )
                                : Center(
                                    child:
                                        Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons
                                              .image_not_supported_outlined,
                                          size:
                                              45,
                                          color: Colors
                                              .grey
                                              .shade400,
                                        ),
                                        const SizedBox(
                                          height:
                                              10,
                                        ),
                                        const Text(
                                          'No Student Card',
                                        ),
                                      ],
                                    ),
                                  ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}