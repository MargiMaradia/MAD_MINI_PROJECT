import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user
  static User? get currentUser => _auth.currentUser;

  // Ensure a user profile exists in 'users' collection for the current user
  static Future<void> ensureUserProfile({String defaultRole = 'student'}) async {
    final user = currentUser;
    if (user == null) return;
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      await _firestore.collection('users').doc(user.uid).set({
        'username': user.displayName ?? (user.email ?? 'User'),
        'email': user.email,
        'mobile': null,
        'role': defaultRole,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  // Student Management
  static Future<void> addStudent({
    required String name,
    required String rollNumber,
    required String email,
    required String phone,
    required String department,
    required String year,
    required String password,
  }) async {
    try {
      // Create user account in Firebase Auth
      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Update user profile
      await userCredential.user?.updateDisplayName(name);
      
      // Store additional student data in Firestore
      await _firestore.collection('students').doc(userCredential.user?.uid).set({
        'name': name,
        'rollNumber': rollNumber,
        'email': email,
        'phone': phone,
        'department': department,
        'year': year,
        'uid': userCredential.user?.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': currentUser?.uid,
        'isActive': true,
        'role': 'student',
      });

      // Also create a user profile in 'users' collection (single source of truth for accounts)
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'username': name,
        'email': email,
        'mobile': phone,
        'role': 'student',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add student: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getStudents() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('students')
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch students: $e');
    }
  }


  static Future<void> deleteStudent(String studentId) async {
    try {
      await _firestore.collection('students').doc(studentId).update({
        'isActive': false,
        'deletedAt': FieldValue.serverTimestamp(),
        'deletedBy': currentUser?.uid,
      });
    } catch (e) {
      throw Exception('Failed to delete student: $e');
    }
  }

  // Book Management
  static Future<void> addBook({
    required String title,
    required String author,
    required String isbn,
    required String category,
    required String description,
    required int totalCopies,
    required int availableCopies,
  }) async {
    try {
      await _firestore.collection('books').add({
        'title': title,
        'author': author,
        'isbn': isbn,
        'category': category,
        'description': description,
        'totalCopies': totalCopies,
        'availableCopies': availableCopies,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': currentUser?.uid,
        'isActive': true,
      });
    } catch (e) {
      throw Exception('Failed to add book: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getBooks() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('books')
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch books: $e');
    }
  }

  // Timetable Management
  static Future<void> addTimetableEntry({
    required String subject,
    required String teacher,
    required String room,
    required String day,
    required String startTime,
    required String endTime,
    required String classLevel,
  }) async {
    try {
      await _firestore.collection('timetable').add({
        'subject': subject,
        'teacher': teacher,
        'room': room,
        'day': day,
        'startTime': startTime,
        'endTime': endTime,
        'classLevel': classLevel,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': currentUser?.uid,
        'isActive': true,
      });
    } catch (e) {
      throw Exception('Failed to add timetable entry: $e');
    }
  }

  static Future<void> updateTimetableWithExtras({
    required String subject,
    required String day,
    required String startTime,
    required String department,
    required String semester,
    required String lectureType,
  }) async {
    try {
      // Find the most recent timetable entry matching subject, day, and startTime
      final snapshot = await _firestore
          .collection('timetable')
          .where('subject', isEqualTo: subject)
          .where('day', isEqualTo: day)
          .where('startTime', isEqualTo: startTime)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final docId = snapshot.docs.first.id;
        await _firestore.collection('timetable').doc(docId).update({
          'department': department,
          'semester': semester,
          'lectureType': lectureType,
        });
      }
    } catch (e) {
      // If the query fails due to missing index, just log it
      // The basic timetable entry is already saved
      // Note: Could not update extra fields
    }
  }

  static Future<List<Map<String, dynamic>>> getTimetable() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('timetable')
          .where('isActive', isEqualTo: true)
          .orderBy('day')
          .orderBy('startTime')
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch timetable: $e');
    }
  }

  // Activity/Event Management
  static Future<void> addActivity({
    required String title,
    required String description,
    required DateTime eventDate,
    required String location,
    required String organizer,
    required String category,
  }) async {
    try {
      await _firestore.collection('activities').add({
        'title': title,
        'description': description,
        'eventDate': Timestamp.fromDate(eventDate),
        'location': location,
        'organizer': organizer,
        'category': category,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': currentUser?.uid,
        'isActive': true,
      });
    } catch (e) {
      throw Exception('Failed to add activity: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getActivities() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('activities')
          .where('isActive', isEqualTo: true)
          .orderBy('eventDate', descending: false)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch activities: $e');
    }
  }

  // Forum/Discussion Management
  static Future<void> addDiscussion({
    required String title,
    required String content,
    required String category,
  }) async {
    try {
      await _firestore.collection('discussions').add({
        'title': title,
        'content': content,
        'category': category,
        'author': currentUser?.displayName ?? 'Anonymous',
        'authorId': currentUser?.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'likes': 0,
        'comments': 0,
      });
    } catch (e) {
      throw Exception('Failed to add discussion: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getDiscussions() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('discussions')
          .where('isActive', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch discussions: $e');
    }
  }

  // Buy/Sell Books Management
  static Future<void> addSellBook({
    required String title,
    required String author,
    required String condition,
    required double price,
    required String description,
    required String sellerId,
    required String sellerName,
  }) async {
    try {
      await _firestore.collection('sellBooks').add({
        'title': title,
        'author': author,
        'condition': condition,
        'price': price,
        'description': description,
        'sellerId': sellerId,
        'sellerName': sellerName,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'isSold': false,
      });
    } catch (e) {
      throw Exception('Failed to add sell book: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getSellBooks() async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('sellBooks')
          .where('isSold', isEqualTo: false)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch sell books: $e');
    }
  }

  // Analytics and Statistics
  static Future<Map<String, int>> getDashboardStats() async {
    try {
      final studentsSnapshot = await _firestore
          .collection('students')
          .where('isActive', isEqualTo: true)
          .get();
      
      final booksSnapshot = await _firestore
          .collection('books')
          .where('isActive', isEqualTo: true)
          .get();
      
      final activitiesSnapshot = await _firestore
          .collection('activities')
          .where('isActive', isEqualTo: true)
          .get();
      
      final discussionsSnapshot = await _firestore
          .collection('discussions')
          .where('isActive', isEqualTo: true)
          .get();

      return {
        'totalStudents': studentsSnapshot.docs.length,
        'totalBooks': booksSnapshot.docs.length,
        'totalActivities': activitiesSnapshot.docs.length,
        'totalDiscussions': discussionsSnapshot.docs.length,
      };
    } catch (e) {
      throw Exception('Failed to fetch dashboard stats: $e');
    }
  }

  // Generic method for real-time updates
  static Stream<QuerySnapshot> getCollectionStream(String collection) {
    return _firestore
        .collection(collection)
        .where('isActive', isEqualTo: true)
        .snapshots();
  }

  // Specialized streams to avoid composite index requirements
  static Stream<QuerySnapshot> getStudentsStream() {
    return _firestore
        .collection('students')
        .where('isActive', isEqualTo: true)
        .snapshots();
  }

  // Leave Requests
  static Future<void> addLeaveRequest({
    required String studentId,
    required String studentName,
    required DateTime fromDate,
    required DateTime toDate,
    required String reason,
  }) async {
    try {
      await _firestore.collection('leaveRequests').add({
        'studentId': studentId,
        'studentName': studentName,
        'fromDate': Timestamp.fromDate(fromDate),
        'toDate': Timestamp.fromDate(toDate),
        'reason': reason,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to submit leave request: $e');
    }
  }

  static Stream<QuerySnapshot> streamLeaveRequestsForStudent(String studentId) {
    return _firestore
        .collection('leaveRequests')
        .where('studentId', isEqualTo: studentId)
        .snapshots();
  }

  static Stream<QuerySnapshot> streamPendingLeaveRequests() {
    return _firestore
        .collection('leaveRequests')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  static Future<void> updateLeaveRequestStatus({
    required String requestId,
    required String status, // 'approved' | 'rejected'
    String? adminNote,
  }) async {
    try {
      await _firestore.collection('leaveRequests').doc(requestId).update({
        'status': status,
        if (adminNote != null) 'adminNote': adminNote,
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': currentUser?.uid,
      });
    } catch (e) {
      throw Exception('Failed to update leave request: $e');
    }
  }

  // Update Methods for Edit Functionality
  static Future<void> updateStudent({
    required String studentId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection('students').doc(studentId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update student: $e');
    }
  }

  static Future<void> updateBook({
    required String bookId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection('books').doc(bookId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update book: $e');
    }
  }

  static Future<void> updateTimetable({
    required String timetableId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection('timetable').doc(timetableId).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update timetable: $e');
    }
  }

  static Future<void> deleteTimetable(String timetableId) async {
    try {
      await _firestore.collection('timetable').doc(timetableId).update({
        'isActive': false,
        'deletedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to delete timetable: $e');
    }
  }

  // Comments System
  static Future<void> addComment({
    required String discussionId,
    required String comment,
  }) async {
    try {
      await _firestore
          .collection('discussions')
          .doc(discussionId)
          .collection('comments')
          .add({
        'comment': comment,
        'author': currentUser?.displayName ?? 'Anonymous',
        'authorId': currentUser?.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Increment comment count
      await _firestore.collection('discussions').doc(discussionId).update({
        'comments': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  static Stream<QuerySnapshot> getComments(String discussionId) {
    return _firestore
        .collection('discussions')
        .doc(discussionId)
        .collection('comments')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  // Book Borrowing System
  static Future<void> borrowBook({
    required String bookId,
    required String studentId,
    required String studentName,
    required String bookTitle,
  }) async {
    try {
      final batch = _firestore.batch();

      // Create borrow record
      final borrowRef = _firestore.collection('borrowedBooks').doc();
      batch.set(borrowRef, {
        'bookId': bookId,
        'studentId': studentId,
        'studentName': studentName,
        'bookTitle': bookTitle,
        'borrowedAt': FieldValue.serverTimestamp(),
        'dueDate': Timestamp.fromDate(DateTime.now().add(const Duration(days: 14))),
        'returnedAt': null,
        'status': 'borrowed',
      });

      // Decrease available copies
      final bookRef = _firestore.collection('books').doc(bookId);
      batch.update(bookRef, {
        'availableCopies': FieldValue.increment(-1),
      });

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to borrow book: $e');
    }
  }

  static Future<void> returnBook(String borrowId, String bookId) async {
    try {
      final batch = _firestore.batch();

      // Update borrow record
      final borrowRef = _firestore.collection('borrowedBooks').doc(borrowId);
      batch.update(borrowRef, {
        'returnedAt': FieldValue.serverTimestamp(),
        'status': 'returned',
      });

      // Increase available copies
      final bookRef = _firestore.collection('books').doc(bookId);
      batch.update(bookRef, {
        'availableCopies': FieldValue.increment(1),
      });

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to return book: $e');
    }
  }

  static Stream<QuerySnapshot> getBorrowedBooks(String studentId) {
    return _firestore
        .collection('borrowedBooks')
        .where('studentId', isEqualTo: studentId)
        .where('status', isEqualTo: 'borrowed')
        .snapshots();
  }

  static Stream<QuerySnapshot> getAllBorrowedBooks() {
    return _firestore
        .collection('borrowedBooks')
        .where('status', isEqualTo: 'borrowed')
        .snapshots();
  }
}