// File: lib/main.dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // ✅ Firebase import

// Auth pages
import 'package:studentology/pages/auth/forgot_password.dart';
import 'package:studentology/pages/auth/login_page.dart';
import 'package:studentology/pages/auth/signup_page.dart';
import 'package:studentology/pages/auth/splash_screen.dart';
import 'package:studentology/pages/auth/student_login_page.dart';

import 'dashboard/categories/students/add_students_page.dart';
import 'dashboard/categories/students/remove_students_page.dart';
import 'dashboard/categories/students/students_list_page.dart';
import 'dashboard/categories/setting/settings_page.dart';
import 'dashboard/categories/students/student_detail_page.dart';

// Dashboard
import 'dashboard/AdminDashboard.dart';
import 'dashboard/student_home.dart';
import 'dashboard/categories/user_management/users_page.dart';

import 'dashboard/categories/user_management/signup_activity.dart';
import 'dashboard/categories/user_management/login_activity.dart';

// Dashboard Categories → Timetable
import 'dashboard/categories/timetable/TimetablePage.dart';
import 'dashboard/categories/timetable/AddTimetablePage.dart';

// Dashboard Categories → Library
import 'dashboard/categories/library/library_page.dart';
import 'dashboard/categories/library/BookPage.dart';
import 'dashboard/categories/library/BookCategoryPage.dart';
import 'dashboard/categories/library/AddBookPage.dart';
import 'dashboard/categories/library/SearchBookPage.dart';
import 'dashboard/categories/library/BookDetailActivity.dart';
import 'dashboard/categories/library/ReviewPage.dart';

// Dashboard Categories → Buy / Sell Books
import 'dashboard/categories/buy_sell_books/buysellbooks_page.dart';
import 'dashboard/categories/buy_sell_books/buy_sell_book_detail_activity.dart';
import 'dashboard/categories/buy_sell_books/add_sell_book_activity.dart';
import 'dashboard/categories/buy_sell_books/reserve_list_activity.dart';
import 'dashboard/categories/buy_sell_books/reserve_booking_detail_activity.dart';

// Dashboard Categories → Forum / Discussion
import 'dashboard/categories/forum_discussion/forum_page.dart';
import 'dashboard/categories/forum_discussion/discussion_form_activity.dart';
import 'dashboard/categories/forum_discussion/add_discussion_form_activity.dart';
import 'dashboard/categories/forum_discussion/comment_activity.dart';
import 'dashboard/categories/forum_discussion/add_comment_activity.dart';

// Dashboard Categories → Activities / Events
import 'dashboard/categories/Activites/activities_page.dart';
import 'dashboard/categories/Activites/add_activities_activity.dart';
import 'dashboard/categories/leave/student_leave_form.dart';
import 'dashboard/categories/leave/student_leave_list.dart';
import 'dashboard/categories/leave/admin_leave_requests_page.dart';

// Dashboard Categories → Users

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // ✅ Required before Firebase
  await Firebase.initializeApp(); // ✅ Initialize Firebase
  runApp(StudentologyApp());
}

class StudentologyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Studentology',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.indigo,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,

      // ✅ SplashScreen is entry point
      home: SplashScreen(),

      // ✅ Static routes (no runtime arguments)
      routes: {
        // 🔑 Auth
        '/login': (context) => LoginPage(),
        '/signup': (context) => SignupPage(),
        '/forgot_password': (context) => ForgotPasswordPage(),
        '/student_login': (context) => StudentLoginPage(),
        '/userPage': (context) => const UsersPage(),

        // 🏠 Admin Dashboard
        '/adminHomePage': (context) => Dashboard(),
        '/settings': (context) => const SettingsPage(),

        // 📅 Timetable
        '/timetable': (context) => TimetablePage(),
        '/addTimetable': (context) => AddTimetableActivity(),

        // 📚 Library
        '/library': (context) => LibraryPage(),
        '/bookList': (context) => BookActivity(),
        '/bookCategories': (context) => BookCategoryActivity(),
        '/addBook': (context) => AddBookActivity(),
        '/searchBook': (context) => SearchBookActivity(),

        // 💸 Buy/Sell Books
        '/bookBuySell': (context) => BookBuySellActivity(),
        '/addSellBook': (context) => AddSellBookActivity(),
        '/reserveList': (context) => ReserveListActivity(),
        '/buySellBooks': (context) => BuySellBookDetailActivity(book: {},),

        // 💬 Forum
        '/forum': (context) => ForumPage(),
        '/discussionForm': (context) => DiscussionFormActivity(),
        '/addDiscussionForm': (context) => AddDiscussionFormPage(),
        '/addComment': (context) => AddCommentActivity(),

        // 🎯 Activities
        '/activities': (context) => ActivitiesActivity(),
        '/addActivity': (context) => AddActivitiesActivity(),
        '/studentLeaveForm': (context) => const StudentLeaveFormPage(),
        '/studentLeaveList': (context) => const StudentLeaveListPage(),
        '/adminLeaveRequests': (context) => const AdminLeaveRequestsPage(),

        // 👨‍🎓 Users
        '/users': (context) => UsersPage(),

        '/addStudents': (context) => AddStudentsPage(),
        '/removeStudents': (context) => RemoveStudentsPage(),
        '/studentsList': (context) => StudentsListPage(),
        '/studentDetail': (context) => const StudentDetailPage(),

        '/userSignup': (context) => const SignupActivity(),
        '/userLogin': (context) => const LoginActivity(),

        // 🎓 Student Dashboard
        '/studentHome': (context) => StudentHomePage(),
      },

      // ✅ Dynamic routes for pages needing arguments
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/bookDetail':
            final book = settings.arguments as Map<String, String>? ?? {
              "Title": "Flutter for Beginners",
              "Author": "John Doe",
              "Description": "An introduction to Flutter framework.",
              "Year": "2024",
              "Availability": "Available",
            };
            return MaterialPageRoute(
              builder: (context) => BookDetailActivity(book: book),
            );

          case '/reviews':
            final bookTitle = settings.arguments as String? ?? "Flutter Basics";
            return MaterialPageRoute(
              builder: (context) => ReviewActivity(bookTitle: bookTitle),
            );

          case '/buySellBookDetail':
            final book = settings.arguments as Map<String, String>? ?? {
              "title": "Clean Code",
              "author": "Robert C. Martin",
              "price": "\$20",
              "condition": "Good",
            };
            return MaterialPageRoute(
              builder: (context) => BuySellBookDetailActivity(book: book),
            );

          case '/reserveBookingDetail':
            final booking = settings.arguments as Map<String, String>? ?? {
              "user": "Student A",
              "book": "Flutter Advanced",
              "date": "2025-08-20",
            };
            return MaterialPageRoute(
              builder: (context) => ReserveBookingDetailActivity(
                booking: booking, reservation: {},
              ),
            );

          case '/comment':
            final discussion = settings.arguments as Map<String, dynamic>? ?? {
              "title": "Default Discussion",
              "author": "Unknown",
              "content": "This is a sample comment page."
            };
            return MaterialPageRoute(
              builder: (context) => CommentActivity(
                discussion: discussion.map((key, value) => MapEntry(key, value.toString())),
              ),
            );

          default:
            return null;
        }
      },
    );
  }
}
