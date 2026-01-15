// admin/admin_layout.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../auth/bloc/auth_event.dart';
import '../../auth/bloc/auth_bloc.dart';
import 'sidebar_navigation.dart';
import 'admin_dashboard.dart';
import '../category/manage_category.dart';
import '../users/manage_users.dart';
import '../users/manage_sellers.dart';
import '../order/report.dart';
import '../product/manage_products.dart';

class AdminLayout extends StatefulWidget {
  const AdminLayout({super.key});

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  int selectedIndex = 0;
  bool _isSidebarVisible = false;

  final pages = const [
    DashboardPage(),
    ManageCategoryPage(),
    ManageUserPage(),
    ManageSellerPage(),
    
    
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isNarrow = width < 800;

    return Scaffold(
      body: Stack(
        children: [
          // Main content area with a top toolbar containing the menu icon
          Row(
            children: [
              // Inline sidebar for wide screens
              if (!isNarrow && _isSidebarVisible)
                Sidebar(
                  selectedIndex: selectedIndex,
                  onItemSelected: (index) {
                    setState(() => selectedIndex = index);
                  },
                ),
              Expanded(
                child: SafeArea(
                  child: Column(
                    children: [
                      Material(
                        color: Colors.transparent,
                        child: Container(
                          height: kToolbarHeight,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              // Menu icon: toggles sidebar visibility
                              IconButton(
                                icon: const Icon(Icons.menu),
                                color: Theme.of(context).iconTheme.color,
                                onPressed: () {
                                  setState(() {
                                    // On narrow screens, open the overlay sidebar.
                                    // On wide screens the sidebar is always visible inline.
                                    _isSidebarVisible = !_isSidebarVisible;
                                  });
                                },
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '   ',
                                  style: Theme.of(context).textTheme.titleLarge,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                             
                            ],
                          ),
                        ),
                      ),
                      Expanded(child: pages[selectedIndex]),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Overlay sidebar for narrow screens
          if (isNarrow && _isSidebarVisible)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _isSidebarVisible = false),
                child: Container(
                  color: Colors.black54,
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: 260,
                    child: SafeArea(
                      child: Sidebar(
                        selectedIndex: selectedIndex,
                        onItemSelected: (index) {
                          setState(() {
                            selectedIndex = index;
                            _isSidebarVisible = false;
                          });
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
