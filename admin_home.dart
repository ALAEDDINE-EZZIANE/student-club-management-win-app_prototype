import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'users_page.dart';
import 'requests_page.dart';
import 'local_member_data_page.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({
    super.key,
  });

  @override
  State<AdminHome> createState() =>
      _AdminHomeState();
}

class _AdminHomeState
    extends State<AdminHome> {
  int selectedPage = 0;

  final Color mainColor =
      const Color(0xFF120044);

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: _buildPage(),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SIDEBAR
  // =========================================================

  Widget _buildSidebar() {
    return Container(
      width: 230,
      color: mainColor,
      child: Column(
        children: [
          const SizedBox(
            height: 35,
          ),

          const Text(
            'TACLUB',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight:
                  FontWeight.bold,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(
            height: 5,
          ),

          const Text(
            'MANAGEMENT',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              letterSpacing: 3,
            ),
          ),

          const SizedBox(
            height: 50,
          ),

          _sideButton(
            icon:
                Icons.dashboard_rounded,
            title: 'Home',
            index: 0,
          ),

          _sideButton(
            icon:
                Icons.people_alt_rounded,
            title: 'Users',
            index: 1,
          ),

          _sideButton(
            icon: Icons
                .person_add_alt_1_rounded,
            title: 'Join Requests',
            index: 2,
          ),

          _sideButton(
            icon:
                Icons.storage_rounded,
            title: 'Local Member Data',
            index: 3,
          ),

          const Spacer(),

          Padding(
            padding:
                const EdgeInsets.only(
              bottom: 25,
            ),
            child: Text(
              'APEX CLUB',
              style: TextStyle(
                color: Colors.white
                    .withOpacity(.4),
                fontSize: 12,
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // SIDEBAR BUTTON
  // =========================================================

  Widget _sideButton({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final bool selected =
        selectedPage == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPage = index;
        });
      },
      child: Container(
        margin:
            const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 5,
        ),
        padding:
            const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 14,
        ),
        decoration:
            BoxDecoration(
          color: selected
              ? Colors.white
                  .withOpacity(.14)
              : Colors.transparent,
          borderRadius:
              BorderRadius.circular(
            12,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: selected
                  ? Colors.white
                  : Colors.white60,
              size: 21,
            ),

            const SizedBox(
              width: 13,
            ),

            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow:
                    TextOverflow
                        .ellipsis,
                style: TextStyle(
                  color: selected
                      ? Colors.white
                      : Colors.white60,
                  fontSize: 14,
                  fontWeight: selected
                      ? FontWeight.w600
                      : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // PAGE
  // =========================================================

  Widget _buildPage() {
    switch (selectedPage) {
      case 1:
        return const UsersPage();

      case 2:
        return const RequestsPage();

      case 3:
        return const LocalMemberDataPage();

      default:
        return _homePage();
    }
  }

  // =========================================================
  // HOME
  // =========================================================

  Widget _homePage() {
    return SingleChildScrollView(
      padding:
          const EdgeInsets.all(35),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
            'Dashboard',
            style: TextStyle(
              fontSize: 32,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 7,
          ),

          Text(
            'TACLUB management overview',
            style: TextStyle(
              color:
                  Colors.grey.shade600,
              fontSize: 15,
            ),
          ),

          const SizedBox(
            height: 30,
          ),

          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore
                .instance
                .collection('users')
                .snapshots(),
            builder: (
              context,
              snapshot,
            ) {
              final int users =
                  snapshot.data?.docs
                          .length ??
                      0;

              return StreamBuilder<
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
                builder: (
                  context,
                  requestSnapshot,
                ) {
                  final int requests =
                      requestSnapshot
                              .data
                              ?.docs
                              .length ??
                          0;

                  return Row(
                    children: [
                      _statCard(
                        title:
                            'Total Users',
                        value:
                            users.toString(),
                        icon: Icons
                            .people_alt_rounded,
                      ),

                      const SizedBox(
                        width: 20,
                      ),

                      _statCard(
                        title:
                            'Club Members',
                        value:
                            users.toString(),
                        icon: Icons
                            .groups_rounded,
                      ),

                      const SizedBox(
                        width: 20,
                      ),

                      _statCard(
                        title:
                            'Pending Requests',
                        value: requests
                            .toString(),
                        icon: Icons
                            .pending_actions_rounded,
                      ),

                      const SizedBox(
                        width: 20,
                      ),

                      _statCard(
                        title:
                            'Connected Users',
                        value: '0',
                        icon:
                            Icons.circle,
                      ),
                    ],
                  );
                },
              );
            },
          ),

          const SizedBox(
            height: 35,
          ),

          const Text(
            'Quick Access',
            style: TextStyle(
              fontSize: 22,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(
            height: 18,
          ),

          GestureDetector(
            onTap: () {},
            child: Container(
              height: 150,
              width: double.infinity,
              decoration:
                  BoxDecoration(
                color: mainColor,
                borderRadius:
                    BorderRadius.circular(
                  25,
                ),
                boxShadow: [
                  BoxShadow(
                    color: mainColor
                        .withOpacity(.2),
                    blurRadius: 20,
                    offset:
                        const Offset(0, 8),
                  ),
                ],
              ),
              child:
                  const Center(
                child: Text(
                  'EVENTS',
                  style: TextStyle(
                    color:
                        Colors.white,
                    fontSize: 30,
                    fontWeight:
                        FontWeight.bold,
                    letterSpacing: 6,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(
            height: 25,
          ),

          GestureDetector(
            onTap: () {
              setState(() {
                selectedPage = 3;
              });
            },
            child: Container(
              height: 110,
              width: double.infinity,
              decoration:
                  BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(
                  22,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withOpacity(.05),
                    blurRadius: 15,
                  ),
                ],
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 25,
                  ),

                  Container(
                    width: 60,
                    height: 60,
                    decoration:
                        BoxDecoration(
                      color: mainColor
                          .withOpacity(.08),
                      borderRadius:
                          BorderRadius
                              .circular(
                        16,
                      ),
                    ),
                    child: Icon(
                      Icons
                          .storage_rounded,
                      color: mainColor,
                      size: 30,
                    ),
                  ),

                  const SizedBox(
                    width: 18,
                  ),

                  const Expanded(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .center,
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        Text(
                          'Local Member Data',
                          style:
                              TextStyle(
                            fontSize:
                                17,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),

                        SizedBox(
                          height: 5,
                        ),

                        Text(
                          'Offline backup of accepted members',
                          style:
                              TextStyle(
                            color:
                                Colors.grey,
                            fontSize:
                                13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Icon(
                    Icons
                        .arrow_forward_ios_rounded,
                    size: 18,
                    color: Colors
                        .grey.shade400,
                  ),

                  const SizedBox(
                    width: 25,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // STAT CARD
  // =========================================================

  Widget _statCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        height: 145,
        padding:
            const EdgeInsets.all(22),
        decoration:
            BoxDecoration(
          color: Colors.white,
          borderRadius:
              BorderRadius.circular(
            20,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withOpacity(.05),
              blurRadius: 15,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: mainColor,
              size: 25,
            ),

            const Spacer(),

            Text(
              value,
              style:
                  const TextStyle(
                fontSize: 29,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 3,
            ),

            Text(
              title,
              style: TextStyle(
                color:
                    Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}