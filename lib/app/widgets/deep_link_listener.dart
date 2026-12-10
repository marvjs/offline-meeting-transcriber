import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_meeting_transcriber/app/app.dart';

class DeepLinkListener extends StatelessWidget {
  const DeepLinkListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppBloc, AppState>(
      listenWhen: (previous, current) =>
          previous.deepLinkUri != current.deepLinkUri,
      listener: (context, state) {
        final uri = state.deepLinkUri;
        if (uri == null) return;

        // No meeting content is opened via external deep links.
        // IMPORTANT: Once handled, tell the bloc to clear the URI
        // so it doesn't navigate again if the widget tree rebuilds.
        context.read<AppBloc>().add(const AppDeepLinkHandled());
      },
      child: child,
    );
  }
}
