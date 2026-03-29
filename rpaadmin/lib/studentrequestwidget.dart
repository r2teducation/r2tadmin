import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudentRequestsWidget extends StatefulWidget {
  const StudentRequestsWidget({super.key});

  @override
  State<StudentRequestsWidget> createState() => _StudentRequestsWidgetState();
}

class _StudentRequestsWidgetState extends State<StudentRequestsWidget> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // =============================
  // APPROVE
  // =============================
  Future<void> _approve(String id) async {
    await _db.collection('students').doc(id).update({
      'status': 'active',
      'approvedAt': FieldValue.serverTimestamp(),
      'approvedBy': 'admin',
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Student approved'),
        backgroundColor: Colors.green,
      ),
    );
  }

  // =============================
  // REJECT
  // =============================
  void _reject(String id) {
    final ctrl = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Reject Student'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter rejection reason',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;

              await _db.collection('students').doc(id).update({
                'status': 'rejected',
                'rejectedAt': FieldValue.serverTimestamp(),
                'rejectedReason': ctrl.text.trim(),
              });

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('❌ Student rejected'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  // =============================
  // UI
  // =============================
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: _db
          .collection('students')
          .where('status', isEqualTo: 'pending')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Center(child: Text('No pending requests'));
        }

        return SingleChildScrollView(
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Name')),
              DataColumn(label: Text('Phone')),
              DataColumn(label: Text('Email')),
              DataColumn(label: Text('Actions')),
            ],
            rows: docs.map((doc) {
              final d = doc.data() as Map<String, dynamic>;

              return DataRow(cells: [
                DataCell(Text(d['name'] ?? '')),
                DataCell(Text(d['phoneNumber'] ?? '')),
                DataCell(Text(d['email'] ?? '')),
                DataCell(Row(
                  children: [
                    ElevatedButton(
                      onPressed: () => _approve(doc.id),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green),
                      child: const Text('Approve'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _reject(doc.id),
                      style:
                          ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: const Text('Reject'),
                    ),
                  ],
                )),
              ]);
            }).toList(),
          ),
        );
      },
    );
  }
}