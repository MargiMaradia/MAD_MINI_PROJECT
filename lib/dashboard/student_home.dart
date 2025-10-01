import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../pages/auth/login_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

class StudentHomePage extends StatefulWidget {
  @override
  _StudentHomePageState createState() => _StudentHomePageState();
}

class _StudentHomePageState extends State<StudentHomePage> {
  String username = "Student";
  String email = "";
  bool _isDarkMode = false;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
  }

  Future<void> _loadUserDetails() async {
    final user = FirebaseService.currentUser;
    if (user != null) {
      setState(() {
        username = user.displayName ?? user.email?.split('@')[0] ?? "Student";
        email = user.email ?? "";
        _isDarkMode = Theme.of(context).brightness == Brightness.dark;
      });
    }
  }

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        backgroundColor: _isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
          title: const Text(
            "Student Dashboard",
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
            IconButton(
              tooltip: 'My Leave Requests',
              icon: const Icon(Icons.event_note),
              onPressed: () => _openLeaveRequests(context),
            ),
            IconButton(
              tooltip: 'Request Leave',
              icon: const Icon(Icons.send),
              onPressed: () => _openLeaveForm(context),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'logout') _logout();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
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
            if (constraints.maxWidth < 768) {
              return _buildMobileLayout();
            } else {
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
                _buildMobileNavItem(Icons.library_books, 'Library', 1),
                _buildMobileNavItem(Icons.book, 'Marketplace', 2),
                _buildMobileNavItem(Icons.calendar_today, 'Timetable', 3),
                _buildMobileNavItem(Icons.event, 'Activities', 4),
                _buildMobileNavItem(Icons.event_note, 'Leave', 5),
              ],
            ),
          ),
        ),
        Expanded(child: _buildMainContent()),
      ],
    );
  }

  Widget _buildDesktopLayout() {
    return Row(
      children: [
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
                      child: const Icon(Icons.person, color: Colors.white, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            username,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _isDarkMode ? Colors.white : Colors.grey[800],
                            ),
                          ),
                          Text(
                            email.isNotEmpty ? email : '$username@studentology.com',
                            style: TextStyle(
                              fontSize: 12,
                              color: _isDarkMode ? Colors.grey[300] : Colors.grey[600],
                            ),
                            overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  children: [
                    _buildNavItem(icon: Icons.dashboard, title: 'Dashboard', index: 0),
                    _buildNavItem(icon: Icons.library_books, title: 'Library', index: 1),
                    _buildNavItem(icon: Icons.book, title: 'Buy/Sell Books', index: 2),
                    _buildNavItem(icon: Icons.calendar_today, title: 'Timetable', index: 3),
                    _buildNavItem(icon: Icons.event, title: 'Activities', index: 4),
                    _buildNavItem(icon: Icons.event_note, title: 'Leave Requests', index: 5),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(child: _buildMainContent()),
      ],
    );
  }

  Widget _buildMobileNavItem(IconData icon, String title, int index) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        width: 90,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.indigo : (_isDarkMode ? Colors.grey[400] : Colors.grey[600]),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? Colors.indigo : (_isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({required IconData icon, required String title, required int index}) {
    final isSelected = _selectedIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? (_isDarkMode ? Colors.indigo[700] : Colors.indigo[100]) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? (_isDarkMode ? Colors.white : Colors.indigo[700]) : (_isDarkMode ? Colors.grey[300] : Colors.grey[600]),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? (_isDarkMode ? Colors.white : Colors.indigo[700]) : (_isDarkMode ? Colors.grey[300] : Colors.grey[600]),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        onTap: () => setState(() => _selectedIndex = index),
      ),
    );
  }

  Widget _buildMainContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardOverview();
      case 1:
        return _buildLibrarySection();
      case 2:
        return _buildBuySellBooksSection();
      case 3:
        return _buildTimetableSection();
      case 4:
        return _buildActivitiesSection();
      case 5:
        return _buildLeaveSection();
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
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.indigo, Colors.indigo[700]!],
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
                  'Welcome, $username',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  'Here\'s a quick look at your campus today.',
                  style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.9)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Quick Overview',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _isDarkMode ? Colors.white : Colors.grey[800]),
          ),
          const SizedBox(height: 16),
          _buildStudentStats(),
          const SizedBox(height: 32),
          Text(
            'Quick Actions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: _isDarkMode ? Colors.white : Colors.grey[800]),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.2,
            children: [
              _buildQuickActionCard('Timetable', Icons.calendar_today, '/timetable'),
              _buildQuickActionCard('Library', Icons.library_books, '/library'),
              _buildQuickActionCard('Buy/Sell', Icons.book, '/bookBuySell'),
              _buildQuickActionCard('Leave', Icons.event_note, '/studentLeaveList'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStudentStats() {
    final user = FirebaseService.currentUser;
    
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('books').where('isActive', isEqualTo: true).snapshots(),
      builder: (context, booksSnapshot) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('activities').where('isActive', isEqualTo: true).snapshots(),
          builder: (context, activitiesSnapshot) {
            return StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('students').doc(user?.uid).snapshots(),
              builder: (context, studentSnapshot) {
                final booksCount = booksSnapshot.hasData ? booksSnapshot.data!.docs.length : 0;
                final activitiesCount = activitiesSnapshot.hasData ? activitiesSnapshot.data!.docs.length : 0;
                
                // Get student's semester/year to calculate courses
                int coursesCount = 6; // Default
                int attendancePercent = 85; // Default
                
                if (studentSnapshot.hasData && studentSnapshot.data != null) {
                  final studentData = studentSnapshot.data!.data() as Map<String, dynamic>?;
                  if (studentData != null) {
                    // Calculate courses based on year
                    final year = studentData['year']?.toString() ?? '1st Year';
                    if (year.contains('1st')) {
                      coursesCount = 5;
                    } else if (year.contains('2nd')) {
                      coursesCount = 6;
                    } else if (year.contains('3rd')) {
                      coursesCount = 7;
                    } else if (year.contains('4th')) {
                      coursesCount = 6;
                    }
                    
                    // Get attendance if available
                    if (studentData['attendance'] != null) {
                      attendancePercent = (studentData['attendance'] as num).toInt();
                    }
                  }
                }

                return LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 900) {
                      return Column(
                        children: [
                          _buildStatCardWithCount('Books Available', booksCount, Icons.library_books, Colors.green),
                          const SizedBox(height: 16),
                          _buildStatCardWithCount('Upcoming Activities', activitiesCount, Icons.event, Colors.orange),
                          const SizedBox(height: 16),
                          _buildStatCardWithCount('My Courses', coursesCount, Icons.school, Colors.blue),
                          const SizedBox(height: 16),
                          _buildStatCardWithCount('Attendance', attendancePercent, Icons.check_circle, Colors.purple, suffix: '%'),
                        ],
                      );
                    } else {
                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: _buildStatCardWithCount('Books Available', booksCount, Icons.library_books, Colors.green)),
                              const SizedBox(width: 16),
                              Expanded(child: _buildStatCardWithCount('Upcoming Activities', activitiesCount, Icons.event, Colors.orange)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: _buildStatCardWithCount('My Courses', coursesCount, Icons.school, Colors.blue)),
                              const SizedBox(width: 16),
                              Expanded(child: _buildStatCardWithCount('Attendance', attendancePercent, Icons.check_circle, Colors.purple, suffix: '%')),
                            ],
                          ),
                        ],
                      );
                    }
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard(String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _isDarkMode ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 12),
          Expanded(
        child: Text(
              title,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _isDarkMode ? Colors.white : Colors.grey[800]),
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16),
        ],
      ),
    );
  }

  Widget _buildStatCardWithCount(String title, int count, IconData icon, Color color, {String suffix = ''}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _isDarkMode ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 28),
              Text(
                '$count$suffix',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _isDarkMode ? Colors.grey[300] : Colors.grey[700],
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
          border: Border.all(color: _isDarkMode ? Colors.grey[600]! : Colors.grey[200]!),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: _isDarkMode ? Colors.indigo[300] : Colors.indigo),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: _isDarkMode ? Colors.white : Colors.grey[800]),
          textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLibrarySection() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Library', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _isDarkMode ? Colors.white : Colors.grey[800])),
          const SizedBox(height: 16),
          Expanded(child: _buildBooksList()),
        ],
      ),
    );
  }

  Widget _buildTimetableSection() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Timetable', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _isDarkMode ? Colors.white : Colors.grey[800])),
          const SizedBox(height: 16),
          Expanded(child: _buildTimetableList()),
        ],
      ),
    );
  }

  Widget _buildActivitiesSection() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Activities & Events', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _isDarkMode ? Colors.white : Colors.grey[800])),
          const SizedBox(height: 16),
          Expanded(child: _buildActivitiesList()),
        ],
      ),
    );
  }

  Widget _buildLeaveSection() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Leave Requests',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: _isDarkMode ? Colors.white : Colors.grey[800],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => _openLeaveForm(context),
                icon: const Icon(Icons.add),
                label: const Text('New'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: _StudentLeaveEmbeddedList(),
          ),
        ],
      ),
    );
  }

  // Embedded list view of student's own leave requests
  // So that we can show it inside the Leave tab without a route change
  // Uses the current user's UID
  // Separate widget to avoid rebuilding too much
  // (keeps the StreamBuilder outside the main scaffold tree where possible)

  Widget _buildSectionTitle(String title, {VoidCallback? onViewAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            child: const Text('View All'),
          ),
      ],
    );
  }

  Widget _buildTimetableList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseService.getCollectionStream('timetable'),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: LinearProgressIndicator(),
          );
        }
        final docs = snapshot.data!.docs.take(5).toList();
        if (docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No timetable found'),
          );
        }
        return Column(
          children: docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return ListTile(
              leading: const Icon(Icons.schedule, color: Colors.indigo),
              title: Text('${data['subject'] ?? 'Subject'} - ${data['day'] ?? ''}'),
              subtitle: Text('${data['startTime'] ?? ''} - ${data['endTime'] ?? ''} • ${data['room'] ?? ''}'),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildBooksList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseService.getCollectionStream('books'),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: LinearProgressIndicator(),
          );
        }
        final docs = snapshot.data!.docs.take(5).toList();
        if (docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No books available'),
          );
        }
        return Column(
          children: docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return ListTile(
              leading: const Icon(Icons.book, color: Colors.indigo),
              title: Text(data['title'] ?? 'Book'),
              subtitle: Text('by ${data['author'] ?? 'Unknown'}'),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildActivitiesList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseService.getCollectionStream('activities'),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: LinearProgressIndicator(),
          );
        }
        final docs = snapshot.data!.docs.take(5).toList();
        if (docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No activities found'),
          );
        }
        return Column(
          children: docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return ListTile(
              leading: const Icon(Icons.event, color: Colors.indigo),
              title: Text(data['title'] ?? 'Event'),
              subtitle: Text(data['location'] ?? ''),
            );
          }).toList(),
        );
      },
    );
  }

  void _openLeaveForm(BuildContext context) {
    Navigator.pushNamed(context, '/studentLeaveForm');
  }

  void _openLeaveRequests(BuildContext context) {
    Navigator.pushNamed(context, '/studentLeaveList');
  }

  Widget _buildBuySellBooksSection() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Buy/Sell Books Marketplace',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: _isDarkMode ? Colors.white : Colors.grey[800],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () => Navigator.pushNamed(context, '/addSellBook'),
                icon: const Icon(Icons.add),
                label: const Text('Sell Book'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Buy and sell books with other students',
            style: TextStyle(
              color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('sellBooks')
                  .where('isSold', isEqualTo: false)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error loading books: ${snapshot.error}',
                      style: TextStyle(
                        color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.book_outlined,
                          size: 64,
                          color: _isDarkMode ? Colors.grey[600] : Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No books for sale yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _isDarkMode ? Colors.white : Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Be the first to list a book!',
                          style: TextStyle(
                            color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                // Sort books by createdAt in memory to avoid composite index
                final books = snapshot.data!.docs.toList();
                books.sort((a, b) {
                  final aData = a.data() as Map<String, dynamic>;
                  final bData = b.data() as Map<String, dynamic>;
                  final aTime = aData['createdAt'] as Timestamp?;
                  final bTime = bData['createdAt'] as Timestamp?;
                  if (aTime == null && bTime == null) return 0;
                  if (aTime == null) return 1;
                  if (bTime == null) return -1;
                  return bTime.compareTo(aTime); // descending order
                });
                return ListView.builder(
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final data = books[index].data() as Map<String, dynamic>;
                    final title = data['title']?.toString() ?? 'Unknown';
                    final author = data['author']?.toString() ?? 'Unknown';
                    final price = data['price']?.toString() ?? '0';
                    final condition = data['condition']?.toString() ?? 'N/A';
                    final sellerName = data['sellerName']?.toString() ?? 'Anonymous';
                    final sellerId = data['sellerId']?.toString() ?? '';
                    final currentUserId = FirebaseService.currentUser?.uid ?? '';
                    final isMyBook = sellerId == currentUserId;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: _isDarkMode ? Colors.grey[800] : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: Container(
                          width: 50,
                          height: 70,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.indigo, Colors.indigo.shade700],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.menu_book,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: _isDarkMode ? Colors.white : Colors.grey[900],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isMyBook)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'My Book',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(
                              'by $author',
                              style: TextStyle(
                                color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    condition,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  Icons.person_outline,
                                  size: 12,
                                  color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    sellerName,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: _isDarkMode ? Colors.grey[400] : Colors.grey[600],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '₹$price',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/buySellBookDetail',
                            arguments: {
                              'title': title,
                              'author': author,
                              'price': '₹$price',
                              'condition': condition,
                              'seller': sellerName,
                              'description': data['description']?.toString() ?? '',
                            },
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentLeaveEmbeddedList extends StatelessWidget {
  const _StudentLeaveEmbeddedList();

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseService.currentUser;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseService.streamLeaveRequestsForStudent(user?.uid ?? ''),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No leave requests yet'));
        }
        final docs = snapshot.data!.docs;
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final status = (data['status'] ?? 'pending') as String;
            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                leading: Icon(Icons.event_note, color: _statusColor(status)),
                title: Text('${(data['fromDate'] as Timestamp).toDate().toString().split(' ').first} → ${(data['toDate'] as Timestamp).toDate().toString().split(' ').first}'),
                subtitle: Text(data['reason'] ?? ''),
                trailing: Text(status.toUpperCase(), style: TextStyle(color: _statusColor(status), fontWeight: FontWeight.bold)),
              ),
            );
          },
        );
      },
    );
  }
}
