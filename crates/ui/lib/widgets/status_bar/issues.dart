import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:mizer/api/contracts/ui.dart';
import 'package:mizer/api/plugin/ffi/bindings.dart';
import 'package:mizer/consts.dart';
import 'package:mizer/extensions/map_extensions.dart';
import 'package:mizer/protos/ui.pb.dart' hide Row;
import 'package:mizer/widgets/tooltip.dart';
import 'package:provider/provider.dart';

class IssuesIndicator extends StatefulWidget {
  const IssuesIndicator({super.key});

  @override
  State<IssuesIndicator> createState() => _IssuesIndicatorState();
}

class _IssuesIndicatorState extends State<IssuesIndicator> with SingleTickerProviderStateMixin {
  late final Ticker ticker;

  CountIssuesResult? issues;
  InlineSpan message = TextSpan();

  @override
  void initState() {
    super.initState();
    context.read<UiApi>().openQueriesPointer().then((pointer) {
      ticker = createTicker((_) => setState(() => issues = pointer.countIssues()));
      ticker.start();
    });
  }

  @override
  Widget build(BuildContext context) {
    bool hasInfos = (issues?.infos ?? 0) > 0;
    bool hasWarnings = (issues?.warnings ?? 0) > 0;
    bool hasErrors = (issues?.errors ?? 0) > 0;

    return MizerTooltip(
      maxWidth: 400,
      builder: (context) => _IssuesTooltip(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          spacing: 4,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (hasInfos) _infos(),
            if (hasInfos)
              Text(issues!.infos.toString(), style: Theme.of(context).textTheme.bodySmall),
            if (hasWarnings) _warnings(),
            if (hasWarnings)
              Text(issues!.warnings.toString(), style: Theme.of(context).textTheme.bodySmall),
            if (hasErrors) _errors(),
            if (hasErrors)
              Text(issues!.errors.toString(), style: Theme.of(context).textTheme.bodySmall),
            if (!hasInfos && !hasWarnings && !hasErrors) _ok(),
          ],
        ),
      ),
    );
  }

  Widget _ok() {
    return Icon(Icons.check, size: 12, color: Colors.greenAccent);
  }

  Widget _errors() {
    return Icon(Icons.error, size: 12, color: Colors.redAccent);
  }

  Widget _warnings() {
    return Icon(Icons.warning, size: 12, color: Colors.amberAccent);
  }

  Widget _infos() {
    return Icon(Icons.info, size: 12, color: Colors.blueAccent);
  }
}

class _IssuesTooltip extends StatefulWidget {
  const _IssuesTooltip({super.key});

  @override
  State<_IssuesTooltip> createState() => _IssuesTooltipState();
}

class _IssuesTooltipState extends State<_IssuesTooltip> {
  List<IssueDetails> issues = [];

  @override
  void initState() {
    super.initState();
    context.read<UiApi>().listIssues().then((issues) => setState(() => this.issues = issues));
  }

  @override
  Widget build(BuildContext context) {
    var textTheme = Theme.of(context).textTheme;
    return ListView(
        shrinkWrap: true,
        children: issues
            .groupListsBy((issue) => issue.hasNodePath() ? issue.nodePath : "Global")
            .mapToList((path, issues) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Container(
                    color: Grey700,
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    child: Text(path, style: textTheme.titleSmall),
                  ),
                  ...issues.map((issue) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Expanded(child: Text(issue.message, style: textTheme.bodyMedium), flex: 4),
                          Flexible(
                              child: Text(issue.level.toString(), style: textTheme.bodySmall?.copyWith(color: colorFromLevel(issue.level))),
                              flex: 1),
                        ]),
                  ))
                ])));
  }

  Color? colorFromLevel(IssueLevel level) {
    if (level == IssueLevel.ERROR) {
      return Colors.red;
    }
    if (level == IssueLevel.WARNING) {
      return Colors.amber;
    }

    return null;
  }
}
