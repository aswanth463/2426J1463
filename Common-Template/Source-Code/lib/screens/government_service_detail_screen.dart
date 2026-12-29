import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

/// Detailed guidance view for one of the 8 verified government services.
class GovernmentServiceDetailScreen extends StatelessWidget {
  const GovernmentServiceDetailScreen({
    super.key,
    required this.service,
  });

  final GovernmentService service;

  @override
  Widget build(BuildContext context) {
    final guidance = DocumentGuidanceService.fromGovernmentService(service);

    return Scaffold(
      appBar: AppBar(
        title: Text(service.title, overflow: TextOverflow.ellipsis),
      ),
      body: DocumentGuidanceView(guidance: guidance),
    );
  }
}
