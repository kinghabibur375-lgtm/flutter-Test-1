import 'package:flutter/material.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _selectedPeriod = 'Monthly';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('INFINITY Dashboard'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedPeriod = value;
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'Daily', child: Text('Daily')),
              PopupMenuItem(value: 'Weekly', child: Text('Weekly')),
              PopupMenuItem(value: 'Monthly', child: Text('Monthly')),
              PopupMenuItem(value: 'Yearly', child: Text('Yearly')),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderStats(),
            SizedBox(height: 20),
            _buildChartsGrid(),
            SizedBox(height: 20),
            _buildRecentActivity(),
            SizedBox(height: 20),
            _buildSystemStatus(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderStats() {
    return Row(
      children: [
        Expanded(child: _buildStatCard('Active Users', '12,354', Icons.people, Colors.blue)),
        SizedBox(width: 12),
        Expanded(child: _buildStatCard('Revenue', '\$45,678', Icons.attach_money, Colors.green)),
        SizedBox(width: 12),
        Expanded(child: _buildStatCard('Tasks', '89', Icons.task_alt, Colors.orange)),
        SizedBox(width: 12),
        Expanded(child: _buildStatCard('Alerts', '3', Icons.warning, Colors.red)),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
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
                '+12%',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartsGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildChartCard('Monthly Sales', 'Line Chart')),
            SizedBox(width: 12),
            Expanded(child: _buildChartCard('Weekly Users', 'Bar Chart')),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildChartCard('Performance', 'Area Chart')),
            SizedBox(width: 12),
            Expanded(child: _buildChartCard('Revenue', 'Pie Chart')),
          ],
        ),
      ],
    );
  }

  Widget _buildChartCard(String title, String type) {
    return Container(
      height: 200,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Type: \$type',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 16),
          Expanded(
            child: Center(
              child: Icon(
                Icons.bar_chart,
                size: 64,
                color: Colors.blue.withOpacity(0.3),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Activity',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16),
          ...List.generate(5, (index) => _buildActivityItem(
            'Activity \${index + 1}',
            'Description of activity \${index + 1}',
            '\${index + 1}m ago',
            Icons.notifications,
          )),
        ],
      ),
    );
  }

  Widget _buildActivityItem(String title, String description, String time, IconData icon) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.blue, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemStatus() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'System Status',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16),
          _buildStatusItem('API Services', 'Operational', Colors.green),
          _buildStatusItem('Database', 'Operational', Colors.green),
          _buildStatusItem('AI Models', 'Operational', Colors.green),
          _buildStatusItem('Voice Recognition', 'Operational', Colors.green),
          _buildStatusItem('Vision Processing', 'Warning', Colors.orange),
        ],
      ),
    );
  }

  Widget _buildStatusItem(String service, String status, Color statusColor) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            service,
            style: TextStyle(color: Colors.white),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: statusColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
