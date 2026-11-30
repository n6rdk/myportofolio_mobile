import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/skill.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

class SkillListScreen extends StatefulWidget {
  const SkillListScreen({super.key});

  @override
  State<SkillListScreen> createState() => _SkillListScreenState();
}

class _SkillListScreenState extends State<SkillListScreen> {
  late Future<List<Skill>> _skillsFuture;

  @override
  void initState() {
    super.initState();
    _skillsFuture = context.read<ApiClient>().getSkills();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getSkills();
    setState(() => _skillsFuture = future);
    await future;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Skills')),
      drawer: const LeftDrawer(),
      body: FutureBuilder<List<Skill>>(
        future: _skillsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _SkillLoadError(
              message: 'Failed to load skills: ${snapshot.error}',
              onRetry: _reload,
            );
          }

          final skills = snapshot.data ?? const <Skill>[];
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
              children: [
                Text(
                  r'$ cat skills.json',
                  style: TextStyle(color: colors.secondary),
                ),
                const SizedBox(height: 6),
                const Text(
                  "A running list of tools I'm learning and leveling up.",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 28),
                if (skills.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Text(
                        'No skills found.',
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ),
                  )
                else
                  ...skills.map((skill) => _SkillGroup(skill: skill)),
                const SizedBox(height: 20),
                const Text(
                  'and more to learn...',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SkillGroup extends StatelessWidget {
  const _SkillGroup({required this.skill});

  final Skill skill;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final technologies = skill.techStack
        .map((technology) => technology.toString())
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.outline),
          bottom: BorderSide(color: colors.outline),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_iconFor(skill.icon), color: colors.primary, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  skill.field,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (technologies.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: technologies.map((technology) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer,
                    border: Border.all(color: colors.outline),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Text(
                    technology,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  IconData _iconFor(String icon) {
    final name = icon.toLowerCase();
    if (name.contains('bug') || name.contains('shield')) {
      return Icons.bug_report_outlined;
    }
    if (name.contains('chart') || name.contains('trend')) {
      return Icons.query_stats;
    }
    if (name.contains('terminal') || name.contains('code')) {
      return Icons.code;
    }
    return Icons.auto_awesome_outlined;
  }
}

class _SkillLoadError extends StatelessWidget {
  const _SkillLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    ),
  );
}
