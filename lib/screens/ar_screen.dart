import 'package:flutter/material.dart';

class ARScreen extends StatefulWidget {
  @override
  _ARScreenState createState() => _ARScreenState();
}

class _ARScreenState extends State<ARScreen> {
  bool _isARSupported = true; // Mock value
  String _selectedObjectType = 'cube';
  int _objectCount = 0;

  @override
  Widget build(BuildContext context) {
    if (!_isARSupported) {
      return Scaffold(
        appBar: AppBar(
          title: Text('AR Mode'),
          backgroundColor: Colors.black,
        ),
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              SizedBox(height: 20),
              Text(
                'AR Not Supported',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'This device does not support AR functionality.',
                style: TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('INFINITY AR Mode'),
        backgroundColor: Colors.black.withOpacity(0.7),
        actions: [
          IconButton(
            icon: Icon(Icons.camera_alt),
            onPressed: _captureScreenshot,
          ),
          IconButton(
            icon: Icon(Icons.clear_all),
            onPressed: _clearAllObjects,
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.view_in_ar,
                    size: 100,
                    color: Colors.blue.withOpacity(0.3),
                  ),
                  SizedBox(height: 20),
                  Text(
                    'AR Camera View',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Point your camera at a surface',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'AR Controls',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildObjectButton('Cube', 'cube', Icons.crop_square),
                      _buildObjectButton('Sphere', 'sphere', Icons.circle),
                      _buildObjectButton('Text', 'text', Icons.text_fields),
                      _buildObjectButton('Model', 'model', Icons.view_in_ar),
                    ],
                  ),

                  SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _addObject,
                        icon: Icon(Icons.add),
                        label: Text('Add Object'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _detectPlanes,
                        icon: Icon(Icons.search),
                        label: Text('Detect Planes'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            top: 100,
            left: 20,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Objects: \$_objectCount',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildObjectButton(String label, String type, IconData icon) {
    bool isSelected = _selectedObjectType == type;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedObjectType = type;
        });
      },
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.grey.withOpacity(0.3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 24,
            ),
            SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addObject() {
    setState(() {
      _objectCount++;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('\${_selectedObjectType.toUpperCase()} added to AR scene'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _detectPlanes() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Detected 2 plane(s)'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _clearAllObjects() {
    setState(() {
      _objectCount = 0;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('All AR objects cleared'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _captureScreenshot() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('AR screenshot captured'),
        backgroundColor: Colors.green,
      ),
    );
  }
}
