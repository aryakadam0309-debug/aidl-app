import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Hand-Drawn Digits Simulation
/// 
/// This simulation allows users to draw digits on a canvas and save them locally.
/// It reuses the interactive drawing interface from the Fellowship Model Training project,
/// adapted to work in a mobile environment using WebView.
class HandDrawnDigitsSim extends StatefulWidget {
  const HandDrawnDigitsSim({super.key});

  @override
  State<HandDrawnDigitsSim> createState() => _HandDrawnDigitsSimState();
}

class _HandDrawnDigitsSimState extends State<HandDrawnDigitsSim> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  Future<void> _initializeWebView() async {
    try {
      // Load the HTML file from assets
      final String htmlContent = await rootBundle.loadString(
        'assets/simulations/handdrawn/index.html',
      );

      // Initialize WebView controller
      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0x00000000))
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (String url) {
              setState(() => _isLoading = true);
            },
            onPageFinished: (String url) {
              setState(() => _isLoading = false);
            },
            onWebResourceError: (WebResourceError error) {
              debugPrint('WebView error: ${error.description}');
            },
          ),
        )
        ..loadHtmlString(
          htmlContent,
          baseUrl: 'https://aidl-vlab.local/',
        );
    } catch (e) {
      debugPrint('Error initializing WebView: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // WebView
            WebViewWidget(controller: _controller),
            
            // Loading indicator
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
            
            // Info button at top-right
            Positioned(
              top: 16,
              right: 16,
              child: Material(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
                child: IconButton(
                  icon: const Icon(Icons.info_outline, color: Colors.white),
                  onPressed: () => _showInfo(context),
                  tooltip: 'About this simulation',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hand-Drawn Digits'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'How to Use:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text('1. Draw the digit shown at the top'),
              Text('2. Try to draw it big and centered'),
              Text('3. Tap "Save Drawing" when done'),
              Text('4. Use "Clear" to start over'),
              Text('5. Use "Undo Last" to remove your previous drawing'),
              SizedBox(height: 16),
              Text(
                'Tips:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text('• Draw with your finger or stylus'),
              Text('• The app suggests which digit to draw next'),
              Text('• All drawings are saved locally on your device'),
              Text('• Try to get 30+ samples of each digit (0-9)'),
              SizedBox(height: 16),
              Text(
                'Keyboard Shortcuts:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 8),
              Text('• Enter: Save drawing'),
              Text('• C: Clear canvas'),
              Text('• Z: Undo last'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }
}
