import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mizer/api/contracts/connections.dart';
import 'package:mizer/api/contracts/console.dart';
import 'package:mizer/api/contracts/effects.dart';
import 'package:mizer/api/contracts/fixtures.dart';
import 'package:mizer/api/contracts/layouts.dart';
import 'package:mizer/api/contracts/mappings.dart';
import 'package:mizer/api/contracts/media.dart';
import 'package:mizer/api/contracts/nodes.dart';
import 'package:mizer/api/contracts/plans.dart';
import 'package:mizer/api/contracts/programmer.dart';
import 'package:mizer/api/contracts/sequencer.dart';
import 'package:mizer/api/contracts/session.dart';
import 'package:mizer/api/contracts/settings.dart';
import 'package:mizer/api/contracts/status.dart';
import 'package:mizer/api/contracts/surfaces.dart';
import 'package:mizer/api/contracts/timecode.dart';
import 'package:mizer/api/contracts/transport.dart';
import 'package:mizer/api/plugin/status.dart';
import 'package:mizer/api/contracts/ui.dart';

import 'package:mizer/api/plugin/app.dart';
import 'package:mizer/api/plugin/connections.dart';
import 'package:mizer/api/plugin/console.dart';
import 'package:mizer/api/plugin/effects.dart';
import 'package:mizer/api/plugin/ffi/api.dart';
import 'package:mizer/api/plugin/ffi/bindings.dart' as ffi;
import 'package:mizer/api/plugin/fixtures.dart';
import 'package:mizer/api/plugin/layouts.dart';
import 'package:mizer/api/plugin/mappings.dart';
import 'package:mizer/api/plugin/media.dart';
import 'package:mizer/api/plugin/nodes.dart';
import 'plans.dart';
import 'programmer.dart';
import 'package:mizer/api/plugin/sequencer.dart';
import 'package:mizer/api/plugin/session.dart';
import 'package:mizer/api/plugin/surfaces.dart';
import 'package:mizer/api/plugin/timecode.dart';
import 'package:mizer/api/plugin/transport.dart';
import 'package:mizer/api/plugin/ui.dart';

class PluginApiProvider extends StatelessWidget {
  final Widget child;
  late final ffi.FFIBindings bindings;

  PluginApiProvider({required this.child}) {
    this.bindings = openBindings();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      child: child,
      providers: [
        RepositoryProvider<ConnectionsApi>(create: (context) => ConnectionsPluginApi(bindings)),
        RepositoryProvider<FixturesApi>(create: (context) => FixturesPluginApi()),
        RepositoryProvider<LayoutsApi>(create: (context) => LayoutsPluginApi(bindings)),
        RepositoryProvider<MediaApi>(create: (context) => MediaPluginApi()),
        RepositoryProvider<NodesApi>(create: (context) => NodesPluginApi(bindings)),
        RepositoryProvider<SessionApi>(create: (context) => SessionPluginApi()),
        RepositoryProvider<TransportApi>(create: (context) => TransportPluginApi(bindings)),
        RepositoryProvider<SequencerApi>(create: (_) => SequencerPluginApi(bindings)),
        RepositoryProvider<ProgrammerApi>(create: (_) => ProgrammerPluginApi(bindings)),
        RepositoryProvider<SettingsApi>(create: (_) => ApplicationPluginApi()),
        RepositoryProvider<ApplicationPluginApi>(create: (_) => ApplicationPluginApi()),
        RepositoryProvider<EffectsApi>(create: (_) => EffectsPluginApi()),
        RepositoryProvider<PlansApi>(create: (_) => PlansPluginApi(bindings)),
        RepositoryProvider<MappingsApi>(create: (_) => MappingsPluginApi()),
        RepositoryProvider<TimecodeApi>(create: (_) => TimecodePluginApi(bindings)),
        RepositoryProvider<StatusApi>(create: (_) => StatusPluginApi(bindings)),
        RepositoryProvider<SurfacesApi>(create: (_) => SurfacesPluginApi()),
        RepositoryProvider<ConsoleApi>(create: (_) => ConsolePluginApi()),
        RepositoryProvider<UiApi>(create: (_) => UiPluginApi(bindings)),
      ],
    );
  }
}
