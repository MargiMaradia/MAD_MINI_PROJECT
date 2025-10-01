import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../services/firebase_service.dart';
import 'package:intl/intl.dart';

class ReserveListActivity extends StatelessWidget {
  const ReserveListActivity({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Reservations",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDarkMode ? Colors.grey[800] : Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseService.getAllBorrowedBooks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading reservations',
                    style: TextStyle(
                      fontSize: 18,
                      color: isDarkMode ? Colors.white : Colors.grey[800],
                    ),
                  ),
                ],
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
                    size: 80,
                    color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No borrowed books',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No books are currently borrowed',
                    style: TextStyle(
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          // Sort borrowed books by borrowedAt in memory to avoid composite index
          final borrowedBooks = snapshot.data!.docs.toList();
          borrowedBooks.sort((a, b) {
            final aData = a.data() as Map<String, dynamic>;
            final bData = b.data() as Map<String, dynamic>;
            final aTime = aData['borrowedAt'] as Timestamp?;
            final bTime = bData['borrowedAt'] as Timestamp?;
            if (aTime == null && bTime == null) return 0;
            if (aTime == null) return 1;
            if (bTime == null) return -1;
            return bTime.compareTo(aTime); // descending order
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: borrowedBooks.length,
            itemBuilder: (context, index) {
              final doc = borrowedBooks[index];
              final data = doc.data() as Map<String, dynamic>;
              
              final studentName = data['studentName']?.toString() ?? 'Unknown Student';
              final bookTitle = data['bookTitle']?.toString() ?? 'Unknown Book';
              final borrowedAt = data['borrowedAt'] as Timestamp?;
              final dueDate = data['dueDate'] as Timestamp?;
              
              String borrowedDateStr = 'N/A';
              String dueDateStr = 'N/A';
              bool isOverdue = false;
              
              if (borrowedAt != null) {
                borrowedDateStr = DateFormat('MMM dd, yyyy').format(borrowedAt.toDate());
              }
              
              if (dueDate != null) {
                final dueDateObj = dueDate.toDate();
                dueDateStr = DateFormat('MMM dd, yyyy').format(dueDateObj);
                isOverdue = DateTime.now().isAfter(dueDateObj);
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.grey[800] : Colors.white,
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
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.indigo, Colors.indigo.shade700],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  title: Text(
                    studentName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isDarkMode ? Colors.white : Colors.grey[900],
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        'Reserved: $bookTitle',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 12,
                            color: isDarkMode ? Colors.grey[500] : Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Borrowed: $borrowedDateStr',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDarkMode ? Colors.grey[500] : Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            isOverdue ? Icons.warning : Icons.event,
                            size: 12,
                            color: isOverdue ? Colors.red : (isDarkMode ? Colors.grey[500] : Colors.grey[500]),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Due: $dueDateStr',
                            style: TextStyle(
                              fontSize: 11,
                              color: isOverdue ? Colors.red : (isDarkMode ? Colors.grey[500] : Colors.grey[500]),
                              fontWeight: isOverdue ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          if (isOverdue) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'OVERDUE',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/reserveBookingDetail',
                      arguments: {
                        'student': studentName,
                        'book': bookTitle,
                        'borrowedAt': borrowedDateStr,
                        'dueDate': dueDateStr,
                        'isOverdue': isOverdue,
                        'borrowId': doc.id,
                        'bookId': data['bookId'],
                      },
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
