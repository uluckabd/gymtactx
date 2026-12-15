import 'dart:typed_data';

import '../model/gym_story.dart';

/// The future renderer must use the selected dimensions and approved content
/// only. Do not embed account data, source metadata or location in PNG files.
abstract interface class StoryPngEncoder {
  Future<Uint8List> encode(StoryContent content);
}

enum StoryShareResult { opened, cancelled, unavailable }

/// A platform implementation opens the OS chooser, never a preselected app.
/// An opened chooser does not imply the user posted anything.
abstract interface class StoryShareSheet {
  Future<StoryShareResult> openPng(Uint8List png, {Uri? appLink});
}

/// No default URL. Supply only verified store or backend destinations.
abstract interface class StoryAppLinks {
  Uri? get publishedAppLink;
}
