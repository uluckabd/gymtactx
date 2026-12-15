import 'package:flutter/foundation.dart';

import '../model/gym_story.dart';
import '../model/social_models.dart';
import '../service/gym_story_service.dart';
import '../service/story_export.dart';

class GymStoryController extends ChangeNotifier {
  GymStoryController(this._service, {this.encoder, this.shareSheet, this.links}) {
    _service.session.addListener(_reset);
    _service.history.addListener(_reset);
    _service.sources?.addListener(_reset);
    _service.team?.addListener(_teamChanged);
    _service.battles?.addListener(_battleChanged);
  }

  final GymStoryService _service;
  final StoryPngEncoder? encoder;
  final StoryShareSheet? shareSheet;
  final StoryAppLinks? links;
  GymStory? _preview;
  StoryRequest? _request;
  StoryFailure? _error;
  bool _busy = false;
  bool _disposed = false;

  GymStory? get preview => _service.current ? _preview : null;
  StoryFailure? get error => _error;
  bool get busy => _busy;
  bool get canExport => encoder != null;
  bool get canShare => canExport && shareSheet != null;

  void prepare(StoryRequest request, StoryOptions options) {
    if (_disposed || !_service.current) return;
    final old = _preview?.content.options;
    if (request == _request && old != null && old.theme == options.theme &&
        old.format == options.format && old.template == options.template &&
        old.privacy == options.privacy && setEquals(old.metrics, options.metrics)) {
      return;
    }
    _preview = null;
    _request = request;
    _error = null;
    try {
      _preview = _service.build(request, options);
    } on StoryFailure catch (failure) {
      _error = failure;
    } on SocialFailure {
      _error = StoryFailure.invalidSource;
    } catch (_) {
      _error = StoryFailure.unavailable;
    }
    notifyListeners();
  }

  void customize(StoryOptions options) {
    final request = _request;
    if (request != null) prepare(request, options);
  }

  void _verify(GymStory reviewed) {
    if (_disposed || !_service.current || !identical(reviewed, _preview)) {
      throw StoryFailure.stalePreview;
    }
  }

  /// Invoke only from an explicit action on the exact preview reviewed.
  /// A preference, history, consent or account change invalidates that action.
  Future<StoryShareResult> shareReviewed(GymStory reviewed,
      {bool includeAppLink = false}) async {
    _verify(reviewed);
    if (_busy) throw StoryFailure.unavailable;
    final renderer = encoder;
    final sheet = shareSheet;
    if (renderer == null) throw StoryFailure.pngUnsupported;
    if (sheet == null) throw StoryFailure.sharingUnsupported;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      _verify(reviewed);
      final bytes = await renderer.encode(reviewed.content);
      _verify(reviewed);
      final format = reviewed.content.options.format;
      const png = [137, 80, 78, 71, 13, 10, 26, 10];
      if (bytes.length < 24 || !listEquals(bytes.sublist(0, 8), png) ||
          ByteData.sublistView(bytes).getUint32(16) != format.width ||
          ByteData.sublistView(bytes).getUint32(20) != format.height) {
        throw StoryFailure.invalidPng;
      }
      final link = includeAppLink ? links?.publishedAppLink : null;
      if (includeAppLink && (link == null || link.scheme != 'https' ||
          link.host.isEmpty || link.userInfo.isNotEmpty)) {
        throw StoryFailure.unavailable;
      }
      _verify(reviewed);
      final result = await sheet.openPng(bytes, appLink: link);
      _verify(reviewed);
      return result;
    } on StoryFailure catch (failure) {
      if (identical(_preview, reviewed)) _error = failure;
      rethrow;
    } catch (_) {
      _verify(reviewed);
      _error = StoryFailure.exportFailed;
      throw StoryFailure.exportFailed;
    } finally {
      if (!_disposed && _service.current) {
        _busy = false;
        notifyListeners();
      }
    }
  }

  void _battleChanged() {
    if (_request?.kind == StoryKind.challenge ||
        _request?.kind == StoryKind.badge) {
      _reset();
    }
  }

  void _teamChanged() {
    if (_request?.kind == StoryKind.teamWorkout) _reset();
  }

  void _reset() {
    _service.invalidate();
    _preview = null;
    _request = null;
    _error = null;
    if (!_service.current) _busy = false;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _service.session.removeListener(_reset);
    _service.history.removeListener(_reset);
    _service.sources?.removeListener(_reset);
    _service.team?.removeListener(_teamChanged);
    _service.battles?.removeListener(_battleChanged);
    _reset();
    super.dispose();
  }
}
