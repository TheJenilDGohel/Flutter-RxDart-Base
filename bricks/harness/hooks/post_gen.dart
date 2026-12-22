import 'dart:io';

import 'package:mason/mason.dart';

/// Prunes unused AI-tool directories based on `ai_tool` so developers only
/// keep the config files for the editors/agents they actually use.
///
/// `AGENTS.md`, `.agents/skills/`, `specs/`, and `scripts/agent/verify.dart`
/// are always kept as the single source of truth.
void run(HookContext context) {
  final aiTool =
      (context.vars['ai_tool'] as String? ?? 'all').trim().toLowerCase();

  void removeDir(String path) {
    final dir = Directory(path);
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }

  void removeFile(String path) {
    final file = File(path);
    if (file.existsSync()) file.deleteSync();
  }

  switch (aiTool) {
    case 'universal':
      removeDir('.claude');
      removeDir('.cursor');
      removeFile('CLAUDE.md');
      removeFile('.mcp.json');
    case 'claude':
      removeDir('.cursor');
    case 'cursor':
      removeDir('.claude');
      removeFile('CLAUDE.md');
      removeFile('.mcp.json');
    default:
      break;
  }

  context.logger.success('AI Agent Harness installed (ai_tool: $aiTool).');
  context.logger.info(
    'Next steps:\n'
    '  • Quality gate:  dart scripts/agent/verify.dart\n'
    '  • New feature:   mason make bloc --feature_name <name>\n'
    '  • Team rules:    edit AGENTS.md §6 (never overwritten)\n'
    '  • With AI:       ask "add a profile screen" or "fix the failing test"',
  );
}
