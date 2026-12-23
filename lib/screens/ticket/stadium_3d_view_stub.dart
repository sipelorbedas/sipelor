import 'package:material_ui/material_ui.dart';

typedef StadiumOrderCallback = void Function(Map<String, dynamic> payload);

class Stadium3dView extends StatelessWidget {
  final Map<String, dynamic> stadiumJson;
  final StadiumOrderCallback onOrderSelected;

  const Stadium3dView({
    super.key,
    required this.stadiumJson,
    required this.onOrderSelected,
  });

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('3D Stadium tidak didukung pada platform ini.'),
    );
  }
}
