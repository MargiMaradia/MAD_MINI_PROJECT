import 'package:flutter/material.dart';
import '../../../services/firebase_service.dart';

class ReserveBookingDetailActivity extends StatefulWidget {
  final Map<String, dynamic> reservation;

  const ReserveBookingDetailActivity({
    super.key,
    required this.reservation, required Map<String, String> booking,
  });

  @override
  State<ReserveBookingDetailActivity> createState() => _ReserveBookingDetailActivityState();
}

class _ReserveBookingDetailActivityState extends State<ReserveBookingDetailActivity> {
  bool _isReturning = false;

  Future<void> _returnBook() async {
    final borrowId = widget.reservation['borrowId'];
    final bookId = widget.reservation['bookId'];

    if (borrowId == null || bookId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Missing book information'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isReturning = true;
    });

    try {
      await FirebaseService.returnBook(borrowId, bookId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Book returned successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isReturning = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final studentName = widget.reservation['student']?.toString() ?? 'Unknown Student';
    final bookTitle = widget.reservation['book']?.toString() ?? 'Unknown Book';
    final borrowedAt = widget.reservation['borrowedAt']?.toString() ?? 'N/A';
    final dueDate = widget.reservation['dueDate']?.toString() ?? 'N/A';
    final isOverdue = widget.reservation['isOverdue'] == true;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey[900] : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          "Reservation Details",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: isDarkMode ? Colors.grey[800] : Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.indigo, Colors.indigo.shade700],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    studentName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Book Information
            _buildInfoCard(
              isDarkMode: isDarkMode,
              title: 'Book Information',
              children: [
                _buildInfoRow(
                  icon: Icons.menu_book,
                  label: 'Book Title',
                  value: bookTitle,
                  isDarkMode: isDarkMode,
                ),
                const Divider(height: 24),
                _buildInfoRow(
                  icon: Icons.calendar_today,
                  label: 'Borrowed Date',
                  value: borrowedAt,
                  isDarkMode: isDarkMode,
                ),
                const Divider(height: 24),
                _buildInfoRow(
                  icon: isOverdue ? Icons.warning : Icons.event,
                  label: 'Due Date',
                  value: dueDate,
                  isDarkMode: isDarkMode,
                  valueColor: isOverdue ? Colors.red : null,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Status Card
            if (isOverdue)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.red, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'OVERDUE',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'This book is overdue. Please return it as soon as possible.',
                            style: TextStyle(
                              fontSize: 13,
                              color: isDarkMode ? Colors.red[200] : Colors.red[900],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // Return Button
            ElevatedButton.icon(
              onPressed: _isReturning ? null : _returnBook,
              icon: _isReturning
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.assignment_return),
              label: Text(
                _isReturning ? 'Processing...' : 'Mark as Returned',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required bool isDarkMode,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.grey[800] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.grey[800],
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required bool isDarkMode,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Colors.indigo,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? (isDarkMode ? Colors.white : Colors.grey[900]),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
