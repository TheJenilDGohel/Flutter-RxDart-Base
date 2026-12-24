import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';

/// Checks direct dependency edges in a feature, not names in source text.
/// Shared APIs outside features and typed response/error/cancellation helpers
/// remain available. This is not a transitive dependency graph checker.
class FeatureLayerBoundaries extends AnalysisRule {
  FeatureLayerBoundaries()
    : super(
        name: 'feature_layer_boundaries',
        description: 'Feature dependencies flow from UI to BLoC to transport.',
      );

  static const LintCode code = LintCode(
    'feature_layer_boundaries',
    'Feature dependency crosses a layer or feature boundary. Use the owning '
        'BLoC, repository, or a shared interface outside features.',
    severity: DiagnosticSeverity.ERROR,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry
      ..addImportDirective(this, visitor)
      ..addExportDirective(this, visitor)
      ..addPartDirective(this, visitor);
  }
}

enum _Layer { ui, bloc, repo, model, other }

class _Feature {
  const _Feature(this.name, this.layer);
  final String name;
  final _Layer layer;

  static _Feature? fromPath(List<String>? path) {
    if (path == null || path.length < 3 || path.first != 'features') {
      return null;
    }
    final layerPath = path.sublist(2);
    final first = layerPath.first;
    final file = layerPath.last.replaceFirst(
      RegExp(r'\.(g|freezed)\.dart$'),
      '.dart',
    );
    final layer = switch (first) {
      'bloc' => _Layer.bloc,
      'repo' || 'repository' || 'repositories' => _Layer.repo,
      'model' || 'models' => _Layer.model,
      'widgets' ||
      'pages' ||
      'views' ||
      'screens' ||
      'ui' ||
      'view' => _Layer.ui,
      _ when file.endsWith('_bloc.dart') => _Layer.bloc,
      _ when file.endsWith('_repo.dart') || file.endsWith('_repository.dart') =>
        _Layer.repo,
      _ when file.endsWith('_model.dart') => _Layer.model,
      _
          when file.endsWith('_page.dart') ||
              file.endsWith('_screen.dart') ||
              file.endsWith('_widget.dart') =>
        _Layer.ui,
      _ => _Layer.other,
    };
    return _Feature(path[1], layer);
  }

  bool permits(_Feature target, {required bool isPart}) {
    if (name != target.name) return false;
    if (isPart) return layer == target.layer || target.layer == _Layer.other;
    return switch (layer) {
      _Layer.ui => target.layer != _Layer.repo,
      _Layer.bloc => target.layer != _Layer.ui,
      _Layer.repo => target.layer != _Layer.ui && target.layer != _Layer.bloc,
      _Layer.model =>
        target.layer == _Layer.model || target.layer == _Layer.other,
      _Layer.other => true,
    };
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);
  final AnalysisRule rule;
  final RuleContext context;

  @override
  void visitImportDirective(ImportDirective node) {
    _namespace(node, node.libraryImport?.uri);
  }

  @override
  void visitExportDirective(ExportDirective node) {
    _namespace(node, node.libraryExport?.uri);
  }

  @override
  void visitPartDirective(PartDirective node) {
    _check(node.uri, node.partInclude?.uri, isPart: true);
  }

  void _namespace(NamespaceDirective node, DirectiveUri? resolved) {
    _check(node.uri, resolved);
    // Check each branch, not only the branch selected by the host platform.
    for (final configuration in node.configurations) {
      _check(configuration.uri, configuration.resolvedUri);
    }
  }

  void _check(
    StringLiteral literal,
    DirectiveUri? resolved, {
    bool isPart = false,
  }) {
    final package = context.package;
    if (package == null || !context.isInLibDir) return;
    final libRoot = package.root.getFolder('lib').path.replaceAll('\\', '/');
    final current = (context.currentUnit ?? context.definingUnit).file.path;
    final owner = _Feature.fromPath(_relative(current, libRoot));
    if (owner == null) return;
    final raw = literal.stringValue;
    final uri = raw == null ? null : Uri.tryParse(raw);
    if (uri == null) return;

    List<String>? target;
    // Import/export elements resolve both package aliases and relative paths
    // to source files. In a conditional directive the element may refer to
    // another branch; only use it for the literal it actually represents.
    if (resolved is DirectiveUriWithSource &&
        resolved.relativeUriString == raw) {
      target = _relative(resolved.source.fullName, libRoot);
    } else {
      final library = context.libraryElement?.uri;
      if (uri.scheme == 'package' &&
          library?.scheme == 'package' &&
          uri.pathSegments.isNotEmpty &&
          library!.pathSegments.first == uri.pathSegments.first) {
        target = uri.pathSegments.skip(1).toList();
      } else if (!uri.hasScheme) {
        try {
          target = _relative(
            Uri.file(current).resolveUri(uri).toFilePath(),
            libRoot,
          );
        } on UnsupportedError {
          // Malformed URIs receive ordinary analyzer diagnostics.
          return;
        } on FormatException {
          return;
        }
      }
    }

    final feature = _Feature.fromPath(target);
    if (feature != null && !owner.permits(feature, isPart: isPart)) {
      rule.reportAtNode(literal);
      return;
    }

    // The shared response, exception and cancellation types are not a
    // transport bypass. A repository may use the Dio CancelToken type.
    final transport =
        target != null &&
        target.length >= 2 &&
        target.first == 'networking' &&
        (target[1] == 'api_base_helper.dart' ||
            target[1] == 'dio_client.dart' ||
            target[1] == 'interceptors');
    final dio =
        uri.scheme == 'package' &&
        uri.pathSegments.isNotEmpty &&
        uri.pathSegments.first == 'dio';
    if ((owner.layer == _Layer.ui && (dio || transport)) ||
        ((owner.layer == _Layer.bloc || owner.layer == _Layer.model) &&
            transport)) {
      rule.reportAtNode(literal);
    }
  }
}

List<String>? _relative(String path, String libRoot) {
  final normalized = path.replaceAll('\\', '/');
  final prefix = '$libRoot/';
  if (!normalized.startsWith(prefix)) return null;
  return normalized.substring(prefix.length).split('/');
}
