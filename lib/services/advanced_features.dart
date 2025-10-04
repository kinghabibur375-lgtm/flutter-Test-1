import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class AdvancedFeatures {
  static const String _judge0ApiUrl = 'https://api.judge0.com/submissions';
  static const Map<String, int> _languageIds = {
    'python': 71,
    'javascript': 63,
    'java': 62,
    'cpp': 54,
    'c': 50,
    'csharp': 51,
    'php': 68,
    'ruby': 72,
    'go': 60,
    'rust': 73,
  };

  static Future<String> executeCode(String code, String language) async {
    try {
      final languageId = _languageIds[language.toLowerCase()] ?? 71;

      final response = await http.post(
        Uri.parse(_judge0ApiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'source_code': code,
          'language_id': languageId,
          'stdin': '',
        }),
      );

      if (response.statusCode == 201) {
        final result = jsonDecode(response.body);
        return 'Code execution result would be displayed here.\nLanguage: \$language\nCode length: \${code.length} characters';
      }

      return 'Error executing code: \${response.statusCode}';
    } catch (e) {
      return 'Error: \$e';
    }
  }

  static Future<String> listDirectory([String? path]) async {
    try {
      Directory directory;

      if (path != null) {
        directory = Directory(path);
      } else {
        directory = await getApplicationDocumentsDirectory();
      }

      if (await directory.exists()) {
        final entities = directory.listSync();
        final fileList = StringBuffer();
        fileList.writeln('Directory: \${directory.path}\n');

        for (var entity in entities) {
          final type = entity is Directory ? 'DIR' : 'FILE';
          fileList.writeln('\$type: \${entity.path.split('/').last}');
        }

        return fileList.toString();
      } else {
        return 'Directory does not exist: \${directory.path}';
      }
    } catch (e) {
      return 'Error listing directory: \$e';
    }
  }

  static Future<String> scheduleTask(String taskName, DateTime scheduleTime, Map<String, dynamic> taskData) async {
    try {
      final tasksDir = await getApplicationDocumentsDirectory();
      final tasksFile = File('\${tasksDir.path}/scheduled_tasks.json');

      List<dynamic> tasks = [];
      if (await tasksFile.exists()) {
        final content = await tasksFile.readAsString();
        tasks = jsonDecode(content);
      }

      tasks.add({
        'id': DateTime.now().millisecondsSinceEpoch,
        'name': taskName,
        'scheduledTime': scheduleTime.toIso8601String(),
        'data': taskData,
        'status': 'scheduled',
        'createdAt': DateTime.now().toIso8601String(),
      });

      await tasksFile.writeAsString(jsonEncode(tasks));
      return 'Task "\$taskName" scheduled for \${scheduleTime.toString()}';
    } catch (e) {
      return 'Error scheduling task: \$e';
    }
  }

  static Map<String, dynamic> generateChartData(String dataType) {
    switch (dataType.toLowerCase()) {
      case 'sales':
        return {
          'title': 'Monthly Sales Data',
          'type': 'line',
          'labels': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
          'data': [120, 190, 300, 500, 200, 300],
        };

      case 'users':
        return {
          'title': 'Weekly Active Users',
          'type': 'bar',
          'labels': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          'data': [1200, 1900, 3000, 5000, 2000, 3000, 2500],
        };

      case 'performance':
        return {
          'title': 'System Performance Metrics',
          'type': 'area',
          'labels': ['00:00', '06:00', '12:00', '18:00', '24:00'],
          'data': [30, 45, 60, 40, 35],
        };

      default:
        return {
          'title': 'Sample Data',
          'type': 'line',
          'labels': ['A', 'B', 'C', 'D', 'E'],
          'data': [10, 20, 30, 40, 50],
        };
    }
  }

  static Future<String> getSystemInfo() async {
    try {
      final info = StringBuffer();
      info.writeln('System Information:');
      info.writeln('Platform: \${Platform.operatingSystem}');
      info.writeln('Version: \${Platform.operatingSystemVersion}');
      info.writeln('Locale: \${Platform.localeName}');
      info.writeln('Processors: \${Platform.numberOfProcessors}');

      final appDir = await getApplicationDocumentsDirectory();
      info.writeln('App Directory: \${appDir.path}');

      return info.toString();
    } catch (e) {
      return 'Error getting system info: \$e';
    }
  }
}
