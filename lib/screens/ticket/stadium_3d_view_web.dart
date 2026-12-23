import 'dart:convert';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
// ignore: depend_on_referenced_packages
import 'package:web/web.dart' as web;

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
  static int _viewCounter = 0;
  late final Future<String> _htmlFuture;
  String? _viewType;
  web.HTMLIFrameElement? _iframe;
  JSFunction? _msgListener;

  @override
  void initState() {
    super.initState();
    _htmlFuture = rootBundle.loadString('assets/web/sjh_stadium_3d.html');

    _msgListener = ((web.MessageEvent event) {
      final raw = event.data.dartify();
      if (raw is Map) {
        if (raw['action'] == 'stadium_ready') {
          _postInitData();
        } else if (raw['action'] == 'book_ticket') {
          widget.onOrderSelected(Map<String, dynamic>.from(raw));
        }
      }
    }).toJS;
    web.window.addEventListener('message', _msgListener);
  }

  String _ensureViewFactory(String html) {
    if (_viewType != null) return _viewType!;
    final vt = 'sjh-stadium-3d-${_viewCounter++}';
    _viewType = vt;

    ui_web.platformViewRegistry.registerViewFactory(vt, (int viewId) {
      final iframe =
          web.document.createElement('iframe') as web.HTMLIFrameElement;
      iframe.style.border = 'none';
      iframe.style.width = '100%';
      iframe.style.height = '100%';
      iframe.style.backgroundColor = '#070f1d';
      final injectedHtml = html.replaceFirst(
        '</head>',
        '<script>window.__INITIAL_STADIUM_CONFIG__ = ${jsonEncode(widget.stadiumJson)};</script></head>',
      );
      iframe.srcdoc = injectedHtml.toJS;
      _iframe = iframe;

      iframe.addEventListener(
        'load',
        ((web.Event _) => _postInitData()).toJS,
      );
      return iframe;
    });

    return vt;
  }

  void _postInitData() {
    final cw = _iframe?.contentWindow;
    if (cw == null) return;
    final msg = {
      'type': 'initStadiumData',
      'payload': widget.stadiumJson,
    };
    cw.postMessage(jsonDecode(jsonEncode(msg)).jsify(), '*'.toJS);
  }

  @override
  void didUpdateWidget(covariant Stadium3dView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.stadiumJson != widget.stadiumJson) {
      _postInitData();
    }
  }

  @override
  void dispose() {
    if (_msgListener != null) {
      web.window.removeEventListener('message', _msgListener);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _htmlFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Gagal memuat aset 3D: ${snapshot.error}',
              style: const TextStyle(color: Colors.white70),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const ColoredBox(
            color: Color(0xFF070F1D),
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFFE91E63)),
            ),
          );
        }
        final viewType = _ensureViewFactory(snapshot.data!);
        return HtmlElementView(viewType: viewType);
      },
    );
  }
}
