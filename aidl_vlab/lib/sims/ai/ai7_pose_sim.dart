import 'package:flutter/material.dart';

/// AI-7: Pose Estimation with PoseNet
///
/// Demonstrates pose estimation concepts (Note: Real pose estimation requires camera/ML models)
class Ai7PoseSim extends StatefulWidget {
  const Ai7PoseSim({super.key});

  @override
  State<Ai7PoseSim> createState() => _Ai7PoseSimState();
}

class KeyPoint {
  final String name;
  final Offset position;
  final double confidence;

  KeyPoint(this.name, this.position, this.confidence);
}

class _Ai7PoseSimState extends State<Ai7PoseSim> {
  List<KeyPoint> _keypoints = [];
  String _selectedPose = 'T-Pose';

  @override
  void initState() {
    super.initState();
    _loadPose(_selectedPose);
  }

  void _loadPose(String poseName) {
    // Predefined poses for demonstration
    Map<String, List<KeyPoint>> poses = {
      'T-Pose': [
        KeyPoint('nose', const Offset(200, 50), 0.95),
        KeyPoint('leftEye', const Offset(190, 45), 0.92),
        KeyPoint('rightEye', const Offset(210, 45), 0.92),
        KeyPoint('leftEar', const Offset(180, 50), 0.88),
        KeyPoint('rightEar', const Offset(220, 50), 0.88),
        KeyPoint('leftShoulder', const Offset(150, 100), 0.90),
        KeyPoint('rightShoulder', const Offset(250, 100), 0.90),
        KeyPoint('leftElbow', const Offset(100, 100), 0.85),
        KeyPoint('rightElbow', const Offset(300, 100), 0.85),
        KeyPoint('leftWrist', const Offset(50, 100), 0.80),
        KeyPoint('rightWrist', const Offset(350, 100), 0.80),
        KeyPoint('leftHip', const Offset(170, 180), 0.88),
        KeyPoint('rightHip', const Offset(230, 180), 0.88),
        KeyPoint('leftKnee', const Offset(170, 260), 0.82),
        KeyPoint('rightKnee', const Offset(230, 260), 0.82),
        KeyPoint('leftAnkle', const Offset(170, 340), 0.75),
        KeyPoint('rightAnkle', const Offset(230, 340), 0.75),
      ],
      'Standing': [
        KeyPoint('nose', const Offset(200, 50), 0.95),
        KeyPoint('leftEye', const Offset(190, 45), 0.92),
        KeyPoint('rightEye', const Offset(210, 45), 0.92),
        KeyPoint('leftEar', const Offset(180, 50), 0.88),
        KeyPoint('rightEar', const Offset(220, 50), 0.88),
        KeyPoint('leftShoulder', const Offset(170, 100), 0.90),
        KeyPoint('rightShoulder', const Offset(230, 100), 0.90),
        KeyPoint('leftElbow', const Offset(160, 150), 0.85),
        KeyPoint('rightElbow', const Offset(240, 150), 0.85),
        KeyPoint('leftWrist', const Offset(165, 190), 0.80),
        KeyPoint('rightWrist', const Offset(235, 190), 0.80),
        KeyPoint('leftHip', const Offset(180, 200), 0.88),
        KeyPoint('rightHip', const Offset(220, 200), 0.88),
        KeyPoint('leftKnee', const Offset(180, 270), 0.82),
        KeyPoint('rightKnee', const Offset(220, 270), 0.82),
        KeyPoint('leftAnkle', const Offset(180, 340), 0.75),
        KeyPoint('rightAnkle', const Offset(220, 340), 0.75),
      ],
      'Sitting': [
        KeyPoint('nose', const Offset(200, 80), 0.95),
        KeyPoint('leftEye', const Offset(190, 75), 0.92),
        KeyPoint('rightEye', const Offset(210, 75), 0.92),
        KeyPoint('leftEar', const Offset(180, 80), 0.88),
        KeyPoint('rightEar', const Offset(220, 80), 0.88),
        KeyPoint('leftShoulder', const Offset(170, 130), 0.90),
        KeyPoint('rightShoulder', const Offset(230, 130), 0.90),
        KeyPoint('leftElbow', const Offset(160, 180), 0.85),
        KeyPoint('rightElbow', const Offset(240, 180), 0.85),
        KeyPoint('leftWrist', const Offset(165, 230), 0.80),
        KeyPoint('rightWrist', const Offset(235, 230), 0.80),
        KeyPoint('leftHip', const Offset(180, 220), 0.88),
        KeyPoint('rightHip', const Offset(220, 220), 0.88),
        KeyPoint('leftKnee', const Offset(180, 240), 0.82),
        KeyPoint('rightKnee', const Offset(220, 240), 0.82),
        KeyPoint('leftAnkle', const Offset(170, 300), 0.75),
        KeyPoint('rightAnkle', const Offset(230, 300), 0.75),
      ],
    };

    setState(() {
      _selectedPose = poseName;
      _keypoints = poses[poseName]!;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildPoseSelector(),
              const SizedBox(height: 16),
              _buildKeypointsDisplay(),
              const SizedBox(height: 16),
              _buildPoseVisualization(),
              const SizedBox(height: 16),
              _buildInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPoseSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Pose',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['T-Pose', 'Standing', 'Sitting'].map((pose) {
                return ChoiceChip(
                  label: Text(pose),
                  selected: _selectedPose == pose,
                  onSelected: (selected) {
                    if (selected) _loadPose(pose);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypointsDisplay() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detected Keypoints',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 200,
              child: ListView.builder(
                itemCount: _keypoints.length,
                itemBuilder: (context, index) {
                  final kp = _keypoints[index];
                  return ListTile(
                    dense: true,
                    title: Text(kp.name),
                    subtitle: Text(
                      'Position: (${kp.position.dx.toInt()}, ${kp.position.dy.toInt()})',
                    ),
                    trailing: Text(
                      'Conf: ${(kp.confidence * 100).toInt()}%',
                      style: TextStyle(
                        color: kp.confidence > 0.8
                            ? Colors.green
                            : Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoseVisualization() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Pose Skeleton',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              height: 400,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomPaint(
                painter: _PosePainter(keypoints: _keypoints),
                size: const Size(double.infinity, 400),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PoseNet & Pose Estimation',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('â€¢ Detects human body keypoints in images/video'),
            const Text(
              'â€¢ 17 keypoints: nose, eyes, ears, shoulders, elbows, wrists, hips, knees, ankles',
            ),
            const Text(
              'â€¢ Each keypoint has position (x, y) and confidence score',
            ),
            const Text('â€¢ Uses convolutional neural networks'),
            const Text(
              'â€¢ Applications: fitness, AR, motion capture, gesture recognition',
            ),
            const SizedBox(height: 12),
            const Text(
              'Note: This is a demonstration. Real pose estimation requires camera input and ML models.',
              style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}

class _PosePainter extends CustomPainter {
  final List<KeyPoint> keypoints;

  _PosePainter({required this.keypoints});

  @override
  void paint(Canvas canvas, Size size) {
    // Define skeleton connections
    final connections = [
      ['nose', 'leftEye'],
      ['nose', 'rightEye'],
      ['leftEye', 'leftEar'],
      ['rightEye', 'rightEar'],
      ['nose', 'leftShoulder'],
      ['nose', 'rightShoulder'],
      ['leftShoulder', 'rightShoulder'],
      ['leftShoulder', 'leftElbow'],
      ['leftElbow', 'leftWrist'],
      ['rightShoulder', 'rightElbow'],
      ['rightElbow', 'rightWrist'],
      ['leftShoulder', 'leftHip'],
      ['rightShoulder', 'rightHip'],
      ['leftHip', 'rightHip'],
      ['leftHip', 'leftKnee'],
      ['leftKnee', 'leftAnkle'],
      ['rightHip', 'rightKnee'],
      ['rightKnee', 'rightAnkle'],
    ];

    // Create keypoint lookup
    final keypointMap = {for (var kp in keypoints) kp.name: kp};

    // Draw connections
    final linePaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    for (var connection in connections) {
      final from = keypointMap[connection[0]];
      final to = keypointMap[connection[1]];
      if (from != null &&
          to != null &&
          from.confidence > 0.5 &&
          to.confidence > 0.5) {
        canvas.drawLine(from.position, to.position, linePaint);
      }
    }

    // Draw keypoints
    for (var kp in keypoints) {
      final paint = Paint()
        ..color = kp.confidence > 0.8 ? Colors.green : Colors.orange
        ..style = PaintingStyle.fill;

      canvas.drawCircle(kp.position, 6, paint);

      final borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(kp.position, 6, borderPaint);
    }
  }

  @override
  bool shouldRepaint(_PosePainter oldDelegate) => true;
}
