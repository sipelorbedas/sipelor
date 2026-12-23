import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

typedef StadiumOrderCallback = void Function(Map<String, dynamic> payload);

class Stadium3dView extends StatefulWidget {
  final Map<String, dynamic> stadiumJson;
  final StadiumOrderCallback onOrderSelected;

  const Stadium3dView({
    super.key,
    required this.stadiumJson,
    required this.onOrderSelected,
  });

  @override
  State<Stadium3dView> createState() => _Stadium3dViewState();
}

class _Stadium3dViewState extends State<Stadium3dView> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF070F1D))
      ..addJavaScriptChannel(
        'SipelorTicketChannel',
        onMessageReceived: (JavaScriptMessage message) {
          try {
            final data = jsonDecode(message.message) as Map<String, dynamic>;
            if (data['action'] == 'book_ticket') {
              widget.onOrderSelected(data);
            }
          } catch (_) {}
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            final encoded = jsonEncode(widget.stadiumJson);
            _controller.runJavaScript('window.initStadiumData($encoded);');
            if (mounted) setState(() => _isLoading = false);
          },
        ),
      )
      ..loadFlutterAsset('assets/web/sjh_stadium_3d.html');
  }

  @override
  void didUpdateWidget(covariant Stadium3dView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stadiumJson != widget.stadiumJson && !_isLoading) {
      final encoded = jsonEncode(widget.stadiumJson);
      _controller.runJavaScript('window.initStadiumData($encoded);');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        WebViewWidget(controller: _controller),
        if (_isLoading)
          const ColoredBox(
            color: Color(0xFF070F1D),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Color(0xFFE91E63)),
                  SizedBox(height: 12),
                  Text(
                    'Memuat Stadion 3D...',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
