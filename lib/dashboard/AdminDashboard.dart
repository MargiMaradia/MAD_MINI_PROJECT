import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isDarkMode = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    // Load theme preference from SharedPreferences or use system theme
    setState(() {
      _isDarkMode = Theme.of(context).brightness == Brightness.dark;
    });
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  Future<void> _signOut() async {
    try {
      await _auth.signOut();
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing out: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        backgroundColor: _isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
          title: const Text(
            "Admin Dashboard",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: _isDarkMode ? Colors.grey[800] : Colors.indigo,
        foregroundColor: Colors.white,
          elevation: 0,
          actions: [
            IconButton(
              icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
              onPressed: _toggleTheme,
              tooltip: _isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'logout') {
                  _signOut();
                } else if (value == 'student_login') {
                  Navigator.pushNamed(context, '/student_login');
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'student_login',
                  child: Row(
                    children: [
                      Icon(Icons.school, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Student Login'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Logout', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            // Responsive layout
            if (constraints.maxWidth < 768) {
              // Mobile layout
              return _buildMobileLayout();
            } else {
              // Desktop layout
              return _buildDesktopLayout();
            }
          },
        ),
      ),
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        // Mobile sidebar as bottom navigation
        Container(
          height: 60,
          decoration: BoxDecoration(
            color: _isDarkMode ? Colors.grey[800] : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildMobileNavItem(Icons.dashboard, 'Dashboard', 0),
                _buildMobileNavItem(Icons.people, 'Students', 1),
                _buildMobileNavItem(Icons.library_books, 'Library', 2),
                _buildMobileNavItem(Icons.calendar_today, 'Timetable', 3),
                _buildMobileNavItem(Icons.book, 'Books', 4),
                _buildMobileNavItem(Icons.forum, 'Forum', 5),
                _buildMobileNavItem(Icons.event, 'Events', 6),
                _buildMobileNavItem(Icons.settings, 'Settings', 7),
              ],
            ),
          ),
        ),
        // Main content
        Expanded(
          child: _buildMainContent(),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
        // Sidebar Navigation
        Container(
          width: 280,
          decoration: BoxDecoration(
            color: _isDarkMode ? Colors.grey[800] : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(2, 0),
              ),
            ],
          ),
          child: Column(
            children: [
              // User Profile Section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _isDarkMode ? Colors.grey[700] : Colors.indigo[50],
                  border: Border(
                    bottom: BorderSide(
                      color: _isDarkMode ? Colors.grey[600]! : Colors.grey[200]!,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.indigo,
                      child: Icon(
                        Icons.admin_panel_settings,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _auth.currentUser?.displayName ?? 'Admin User',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _isDarkMode ? Colors.white : Colors.grey[800],
                            ),
                          ),
                          Text(
                            _auth.currentUser?.email ?? 'admin@studentology.com',
                            style: TextStyle(
                              fontSize: 12,
                              color: _isDarkMode ? Colors.grey[300] : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Navigation Menu
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    _buildNavItem(
                      icon: Icons.dashboard,
                      title: 'Dashboard',
                      index: 0,
                    ),
                    _buildNavItem(
                      icon: Icons.people,
                      title: 'Student Management',
                      index: 1,
                    ),
                    _buildNavItem(
                      icon: Icons.library_books,
                      title: 'Library',
                      index: 2,
                    ),
                    _buildNavItem(
                      icon: Icons.calendar_today,
                      title: 'Timetable',
                      index: 3,
                    ),
                    _buildNavItem(
                      icon: Icons.book,
                      title: 'Buy/Sell Books',
                      index: 4,
                    ),
                    _buildNavItem(
                      icon: Icons.forum,
                      title: 'Forum',
                      index: 5,
                    ),
                    _buildNavItem(
                      icon: Icons.event,
                      title: 'Activities',
                      index: 6,
                    ),
                    _buildNavItem(
                      icon: Icons.settings,
                      title: 'Settings',
                      index: 7,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Main Content Area
        Expanded(
          child: _buildMainContent(),
        ),
      ],
    );
  }

  Widget _buildMobileNavItem(IconData icon, String title, int index) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      child: Container(
        width: 80,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? Colors.indigo
                  : (_isDarkMode ? Colors.grey[400] : Colors.grey[600]),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: isSelected
                    ? Colors.indigo
                    : (_isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected
            ? (_isDarkMode ? Colors.indigo[700] : Colors.indigo[100])
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected
              ? (_isDarkMode ? Colors.white : Colors.indigo[700])
              : (_isDarkMode ? Colors.grey[300] : Colors.grey[600]),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected
                ? (_isDarkMode ? Colors.white : Colors.indigo[700])
                : (_isDarkMode ? Colors.grey[300] : Colors.grey[600]),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
              onTap: () {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildMainContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardOverview();
      case 1:
        return _buildStudentManagement();
      case 2:
        return _buildLibraryManagement();
      case 3:
        return _buildTimetableManagement();
      case 4:
        return _buildBuySellManagement();
      case 5:
        return _buildForumManagement();
      case 6:
        return _buildActivitiesManagement();
      case 7:
        return _buildSettings();
      default:
        return _buildDashboardOverview();
    }
  }

  Widget _buildDashboardOverview() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.indigo,
                  Colors.indigo[700]!,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.indigo.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, Admin!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Here\'s what\'s happening in your institution today.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.white, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      DateTime.now().toString().split(' ')[0],
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // Stats Cards - Dynamic Data
          Text(
            'Statistics Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.grey[800],
            ),
          ),
          const SizedBox(height: 16),
          _buildDynamicStats(),
          const SizedBox(height: 32),
          
          // Quick Actions - Always 2x2 Grid
          Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.grey[800],
            ),
          ),
          const SizedBox(height: 16),
          // 2x2 Grid Layout for Quick Actions
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.2,
                  children: [
                    _buildQuickActionCard('Add Student', Icons.person_add, '/addStudents'),
                    _buildQuickActionCard('Add Book', Icons.add_box, '/addBook'),
                    _buildQuickActionCard('Create Event', Icons.event_available, '/addActivity'),
              _buildQuickActionCard('View Library', Icons.library_books, '/library'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _isDarkMode ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 24),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _isDarkMode ? Colors.white : Colors.grey[800],
                ),
            ),
          ],
        ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: _isDarkMode ? Colors.grey[300] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(String title, IconData icon, String route) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _isDarkMode ? Colors.grey[800] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isDarkMode ? Colors.grey[600]! : Colors.grey[200]!,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: _isDarkMode ? Colors.indigo[300] : Colors.indigo,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _isDarkMode ? Colors.white : Colors.grey[800],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentManagement() {
    return Padding(
      padding: const EdgeInsets.all(24),
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Student Management',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: _isDarkMode ? Colors.white : Colors.grey[800],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/studentsList'),
                        icon: const Icon(Icons.list, size: 18),
                        label: const Text('View All', style: TextStyle(fontSize: 13)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[600],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/addStudents'),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add', style: TextStyle(fontSize: 13)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigo,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: () => Navigator.pushNamed(context, '/adminLeaveRequests'),
                        icon: const Icon(Icons.event_note, size: 18),
                        label: const Text('Leaves', style: TextStyle(fontSize: 13)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: _isDarkMode ? Colors.grey[800] : Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Quick Stats (Dynamic)
                    StreamBuilder<QuerySnapshot>(
                      stream: FirebaseService.getStudentsStream(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return Row(
                            children: [
                              Expanded(child: _buildQuickStatCard('Total Students', '...', Icons.people, Colors.blue)),
                              const SizedBox(width: 16),
                              Expanded(child: _buildQuickStatCard('New This Month', '...', Icons.person_add, Colors.green)),
                              const SizedBox(width: 16),
                              Expanded(child: _buildQuickStatCard('Active Students', '...', Icons.check_circle, Colors.orange)),
                            ],
                          );
                        }
                        final docs = snapshot.data!.docs;
                        final total = docs.length;
                        final now = DateTime.now();
                        int newThisMonth = 0;
                        int active = 0;
                        for (final d in docs) {
                          final data = d.data() as Map<String, dynamic>;
                          if ((data['isActive'] as bool?) == true) {
                            active++;
                          }
                          final ts = data['createdAt'];
                          if (ts is Timestamp) {
                            final dt = ts.toDate();
                            if (dt.year == now.year && dt.month == now.month) {
                              newThisMonth++;
                            }
                          }
                        }
                        return Row(
                          children: [
                            Expanded(child: _buildQuickStatCard('Total Students', total.toString(), Icons.people, Colors.blue)),
                            const SizedBox(width: 16),
                            Expanded(child: _buildQuickStatCard('New This Month', newThisMonth.toString(), Icons.person_add, Colors.green)),
                            const SizedBox(width: 16),
                            Expanded(child: _buildQuickStatCard('Active Students', active.toString(), Icons.check_circle, Colors.orange)),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    // Recent Students
                    Text(
                      'Recent Students',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _isDarkMode ? Colors.white : Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: _buildRecentStudentsList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isDarkMode ? Colors.grey[700] : Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.grey[800],
            ),
          ),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: _isDarkMode ? Colors.grey[300] : Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentStudentsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseService.getCollectionStream('students'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              color: Colors.indigo,
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Center(
            child: Text(
              'No students found',
              style: TextStyle(
                color: _isDarkMode ? Colors.grey[300] : Colors.grey[600],
              ),
            ),
          );
        }

        List<QueryDocumentSnapshot> students = snapshot.data!.docs.take(5).toList();

        return ListView.builder(
          itemCount: students.length,
          itemBuilder: (context, index) {
            final student = students[index];
            final data = student.data() as Map<String, dynamic>;
            
            return InkWell(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/studentDetail',
                  arguments: student.id,
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isDarkMode ? Colors.grey[700] : Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.indigo,
                      child: Text(
                        data['name']?.toString().substring(0, 1).toUpperCase() ?? 'S',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['name']?.toString() ?? 'Unknown',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: _isDarkMode ? Colors.white : Colors.grey[800],
                            ),
                          ),
                          Text(
                            '${data['department']?.toString() ?? 'N/A'} • ${data['year']?.toString() ?? 'N/A'}',
                            style: TextStyle(
                              fontSize: 12,
                              color: _isDarkMode ? Colors.grey[300] : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLibraryManagement() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Library Management',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.grey[800],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _buildFeatureGrid([
              _buildFeatureCard('Books', Icons.library_books, '/library'),
              _buildFeatureCard('Add Book', Icons.add_box, '/addBook'),
              _buildFeatureCard('Categories', Icons.category, '/bookCategories'),
              _buildFeatureCard('Search', Icons.search, '/searchBook'),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildTimetableManagement() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Timetable Management',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.grey[800],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _buildFeatureGrid([
              _buildFeatureCard('View Timetable', Icons.calendar_today, '/timetable'),
              _buildFeatureCard('Add Schedule', Icons.add, '/addTimetable'),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildBuySellManagement() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Buy/Sell Books Management',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.grey[800],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _buildFeatureGrid([
              _buildFeatureCard('View Books', Icons.book, '/bookBuySell'),
              _buildFeatureCard('Add Book', Icons.add, '/addSellBook'),
              _buildFeatureCard('Reservations', Icons.bookmark, '/reserveList'),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildForumManagement() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Forum Management',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.grey[800],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _buildFeatureGrid([
              _buildFeatureCard('Discussions', Icons.forum, '/forum'),
              _buildFeatureCard('Add Discussion', Icons.add_comment, '/addDiscussionForm'),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildActivitiesManagement() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Activities Management',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.grey[800],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _buildFeatureGrid([
              _buildFeatureCard('View Activities', Icons.event, '/activities'),
              _buildFeatureCard('Add Activity', Icons.add, '/addActivity'),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicStats() {
    return FutureBuilder<Map<String, int>>(
      future: FirebaseService.getDashboardStats(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildLoadingStats();
        }
        
        if (snapshot.hasError || !snapshot.hasData) {
          return _buildErrorStats();
        }
        
        final data = snapshot.data!;
        final studentCount = (data['totalStudents'] ?? 0).toString();
        final bookCount = (data['totalBooks'] ?? 0).toString();
        final eventCount = (data['totalActivities'] ?? 0).toString();
        final forumCount = (data['totalDiscussions'] ?? 0).toString();
        
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 600) {
              // Mobile layout - single column
              return Column(
                children: [
                  _buildStatCard('Total Students', studentCount, Icons.people, Colors.blue),
                  const SizedBox(height: 16),
                  _buildStatCard('Books Available', bookCount, Icons.library_books, Colors.green),
                  const SizedBox(height: 16),
                  _buildStatCard('Active Events', eventCount, Icons.event, Colors.orange),
                  const SizedBox(height: 16),
                  _buildStatCard('Forum Posts', forumCount, Icons.forum, Colors.purple),
                ],
              );
            } else if (constraints.maxWidth < 900) {
              // Tablet layout - 2 columns
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _buildStatCard('Total Students', studentCount, Icons.people, Colors.blue)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildStatCard('Books Available', bookCount, Icons.library_books, Colors.green)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildStatCard('Active Events', eventCount, Icons.event, Colors.orange)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildStatCard('Forum Posts', forumCount, Icons.forum, Colors.purple)),
                    ],
                  ),
                ],
              );
            } else {
              // Desktop layout - 4 columns
              return Row(
                children: [
                  Expanded(child: _buildStatCard('Total Students', studentCount, Icons.people, Colors.blue)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildStatCard('Books Available', bookCount, Icons.library_books, Colors.green)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildStatCard('Active Events', eventCount, Icons.event, Colors.orange)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildStatCard('Forum Posts', forumCount, Icons.forum, Colors.purple)),
                ],
              );
            }
          },
        );
      },
    );
  }

  Widget _buildLoadingStats() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            children: [
              _buildStatCard('Total Students', '...', Icons.people, Colors.blue),
              const SizedBox(height: 16),
              _buildStatCard('Books Available', '...', Icons.library_books, Colors.green),
              const SizedBox(height: 16),
              _buildStatCard('Active Events', '...', Icons.event, Colors.orange),
              const SizedBox(height: 16),
              _buildStatCard('Forum Posts', '...', Icons.forum, Colors.purple),
            ],
          );
        } else if (constraints.maxWidth < 900) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: _buildStatCard('Total Students', '...', Icons.people, Colors.blue)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildStatCard('Books Available', '...', Icons.library_books, Colors.green)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildStatCard('Active Events', '...', Icons.event, Colors.orange)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildStatCard('Forum Posts', '...', Icons.forum, Colors.purple)),
                ],
              ),
            ],
          );
        } else {
          return Row(
            children: [
              Expanded(child: _buildStatCard('Total Students', '...', Icons.people, Colors.blue)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard('Books Available', '...', Icons.library_books, Colors.green)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard('Active Events', '...', Icons.event, Colors.orange)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard('Forum Posts', '...', Icons.forum, Colors.purple)),
            ],
          );
        }
      },
    );
  }

  Widget _buildErrorStats() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            children: [
              _buildStatCard('Total Students', '0', Icons.people, Colors.blue),
              const SizedBox(height: 16),
              _buildStatCard('Books Available', '0', Icons.library_books, Colors.green),
              const SizedBox(height: 16),
              _buildStatCard('Active Events', '0', Icons.event, Colors.orange),
              const SizedBox(height: 16),
              _buildStatCard('Forum Posts', '0', Icons.forum, Colors.purple),
            ],
          );
        } else if (constraints.maxWidth < 900) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: _buildStatCard('Total Students', '0', Icons.people, Colors.blue)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildStatCard('Books Available', '0', Icons.library_books, Colors.green)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildStatCard('Active Events', '0', Icons.event, Colors.orange)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildStatCard('Forum Posts', '0', Icons.forum, Colors.purple)),
                ],
              ),
            ],
          );
        } else {
          return Row(
            children: [
              Expanded(child: _buildStatCard('Total Students', '0', Icons.people, Colors.blue)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard('Books Available', '0', Icons.library_books, Colors.green)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard('Active Events', '0', Icons.event, Colors.orange)),
              const SizedBox(width: 16),
              Expanded(child: _buildStatCard('Forum Posts', '0', Icons.forum, Colors.purple)),
            ],
          );
        }
      },
    );
  }

  // Removed deprecated combined stats stream using undefined FirebaseService.getCollection

  Widget _buildSettings() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Settings',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _isDarkMode ? Colors.white : Colors.grey[800],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: _buildFeatureGrid([
              _buildFeatureCard('General Settings', Icons.settings, '/settings'),
              _buildFeatureCard('User Management', Icons.people, '/users'),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureGrid(List<Widget> features) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: features,
    );
  }

  Widget _buildFeatureCard(String title, IconData icon, String route) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _isDarkMode ? Colors.grey[800] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: _isDarkMode ? Colors.indigo[300] : Colors.indigo,
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _isDarkMode ? Colors.white : Colors.grey[800],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
