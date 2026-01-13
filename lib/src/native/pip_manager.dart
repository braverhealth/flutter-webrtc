import 'dart:io';

import 'utils.dart';

/// Manager for Picture-in-Picture video frame forwarding.
/// 
/// This class allows you to configure which video renderer's frames
/// should be forwarded to the native PiP controller on iOS.
class PiPManager {
  PiPManager._();
  
  static final PiPManager instance = PiPManager._();
  
  /// Sets the texture ID of the video renderer whose frames should be
  /// forwarded to the PiP controller.
  /// 
  /// Set to -1 to forward frames from any renderer (first one that renders).
  /// 
  /// Only works on iOS.
  Future<void> setActiveTextureId(int textureId) async {
    if (!Platform.isIOS) return;
    
    await WebRTC.invokeMethod('setPipActiveTextureId', {
      'textureId': textureId,
    });
  }
  
  /// Enables or disables PiP frame forwarding.
  ///
  /// When enabled, video frames from the active texture will be forwarded
  /// to the native PiP controller for display in the PiP window.
  ///
  /// Only works on iOS.
  Future<void> setActive(bool active) async {
    if (!Platform.isIOS) return;

    await WebRTC.invokeMethod('setPipActive', {
      'active': active,
    });
  }

  /// Registers a video track for background rendering during PiP mode.
  ///
  /// This ensures the track continues to receive and forward frames to PiP
  /// even when the Flutter UI is not rendering it (e.g., when the app is
  /// in background).
  ///
  /// [trackId] is the WebRTC track ID.
  /// [streamId] is the media stream ID containing the track.
  /// [peerConnectionId] is the peer connection ID (optional).
  ///
  /// Only works on iOS.
  Future<void> registerBackgroundTrack({
    required String trackId,
    required String streamId,
    String? peerConnectionId,
  }) async {
    if (!Platform.isIOS) return;

    await WebRTC.invokeMethod('registerPipBackgroundTrack', {
      'trackId': trackId,
      'streamId': streamId,
      'peerConnectionId': peerConnectionId ?? '',
    });
  }

  /// Unregisters a video track from background rendering.
  ///
  /// Call this when a remote participant leaves or their video track
  /// is no longer needed for PiP.
  ///
  /// Only works on iOS.
  Future<void> unregisterBackgroundTrack(String trackId) async {
    if (!Platform.isIOS) return;

    await WebRTC.invokeMethod('unregisterPipBackgroundTrack', {
      'trackId': trackId,
    });
  }

  /// Unregisters all video tracks from background rendering.
  ///
  /// Call this when the call ends.
  ///
  /// Only works on iOS.
  Future<void> unregisterAllBackgroundTracks() async {
    if (!Platform.isIOS) return;

    await WebRTC.invokeMethod('unregisterAllPipBackgroundTracks');
  }
}
