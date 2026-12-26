import 'package:flutter/material.dart';

import '../../../../core/ui/page_kit.dart';

/// Says in plain words where the data is.
class DataInfoView extends StatelessWidget {
  const DataInfoView({super.key});

  @override
  Widget build(BuildContext context) => const SubPage(title: 'Your data', children: [
        PanelGroup(title: 'On this phone', children: [
          Text('Everything you enter is saved here first. The app works without an account and without a network. '
              'Which app is open and which address a browser shows is only looked at for blocking and is never saved '
              'or sent. Kept notifications stay on this phone too.'),
          SizedBox(height: 8),
        ]),
        PanelGroup(title: 'In your account', children: [
          Text('With an account, tasks, routines, goals, habits, focus sessions, wellbeing and screen time are copied to a '
              'Supabase database, over an encrypted connection. Only your account can read them through the app. They are '
              'not end-to-end encrypted: whoever runs the server could read them.\n\n'
              'The recovery journal is only copied if you switch that on.'),
          SizedBox(height: 8),
        ]),
        PanelGroup(title: 'Seen by others', children: [
          Text('Your name, emblem, level and focus minutes appear on the weekly list only if you choose it. Buddies you '
              'accepted see your focus minutes. People in the same room see your name and level. '
              'Nobody sees your recovery.'),
          SizedBox(height: 8),
        ]),
        PanelGroup(title: 'The coach', children: [
          Text('Without a key it answers on the phone. With your own Gemini key, your messages go to Google. Your numbers of '
              'the day are only added if you switch that on.'),
          SizedBox(height: 8),
        ]),
        PanelGroup(title: 'Leaving', children: [
          Text('On your profile you can save a copy of everything, delete the account with all its rows on the server, or '
              'reset the app.'),
          SizedBox(height: 8),
        ]),
      ]);
}
