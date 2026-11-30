import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/experience.dart';

class ExperienceDetailScreen extends StatelessWidget {
  const ExperienceDetailScreen({super.key, required this.experience});

  final Experience experience;

  String _displayValue(Object? value) => value?.toString() ?? 'Not provided';

  @override
  Widget build(BuildContext context) {
    final thumbnail = experience.thumbnail?.trim() ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(experience.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              experience.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            _DetailField(label: 'Title', value: experience.title),
            _DetailField(
              label: 'Description',
              value: experience.description,
            ),
            _DetailField(label: 'Category', value: experience.category),
            _DetailField(
              label: 'Thumbnail URL',
              value: _displayValue(experience.thumbnail),
            ),
            if (thumbnail.isNotEmpty) ...[
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  thumbnail,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const SizedBox(
                    height: 120,
                    child: Center(child: Icon(Icons.broken_image_outlined)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            _DetailField(
              label: 'Started at',
              value: _displayValue(experience.startedAt),
            ),
            _DetailField(
              label: 'Ended at',
              value: _displayValue(experience.endedAt),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        SelectableText(value),
      ],
    ),
  );
}
