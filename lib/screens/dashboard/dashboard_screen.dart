import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/dashboard_models.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();
  Future<DashboardStats>? _statsFuture;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() {
    final token = Provider.of<AuthProvider>(context, listen: false).token;
    if (token != null) {
      setState(() {
        _statsFuture = _apiService.getDashboardStats(token);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<DashboardStats>(
        future: _statsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No data loaded'));
          }

          final stats = snapshot.data!;
          return RefreshIndicator(
            onRefresh: () async {
              _loadStats();
              await _statsFuture;
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Welcome, ${user?.fullName ?? 'Teacher'}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 20),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  children: [
                    _buildStatCard('Tests', stats.totalTests.toString(), Colors.blue, Icons.assignment),
                    _buildStatCard('Subjects', stats.totalSubjects.toString(), Colors.green, Icons.book),
                    _buildStatCard('Students', stats.totalStudents.toString(), Colors.orange, Icons.people),
                    _buildStatCard('Avg Score', stats.averageScore.toStringAsFixed(1), Colors.purple, Icons.analytics),
                  ],
                ),
                const SizedBox(height: 24),
                const Text("Recent Tests", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                if (stats.recentTests.isEmpty)
                  const Card(child: Padding(padding: EdgeInsets.all(16), child: Center(child: Text("No recent tests")))),
                ...stats.recentTests.map((t) => Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.assignment_turned_in)),
                    title: Text(t['title'] ?? 'Unknown Test', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('Max Marks: ${t['max_marks']}'),
                  ),
                )),
                const SizedBox(height: 24),
                const Text("Recent Students", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                if (stats.recentStudents.isEmpty)
                  const Card(child: Padding(padding: EdgeInsets.all(16), child: Center(child: Text("No recent students")))),
                ...stats.recentStudents.map((s) => Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(s['name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(s['roll_no'] ?? ''),
                  ),
                )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 32, color: color),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: TextStyle(fontSize: 14, color: color.withOpacity(0.8))),
        ],
      ),
    );
  }
}
