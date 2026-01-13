#import <Foundation/Foundation.h>
#import <WebRTC/RTCVideoTrack.h>
#import <WebRTC/RTCVideoRenderer.h>

NS_ASSUME_NONNULL_BEGIN

/// A lightweight renderer that attaches to video tracks to forward frames to PiP.
/// This renderer doesn't do any pixel buffer conversion - it just forwards frames
/// to the FlutterRTCPiPManager for PiP display.
@interface FlutterRTCPiPBackgroundRenderer : NSObject <RTCVideoRenderer>

/// The track ID this renderer is attached to.
@property (nonatomic, copy, readonly) NSString *trackId;

/// Initialize with a track ID.
- (instancetype)initWithTrackId:(NSString *)trackId;

/// Attach to a video track to start receiving frames.
- (void)attachToTrack:(RTCVideoTrack *)track;

/// Detach from the current video track.
- (void)detach;

@end

/// Manager for background renderers used during PiP mode.
/// This ensures all remote video tracks have a renderer attached
/// even when the Flutter UI is not rendering them.
@interface FlutterRTCPiPBackgroundRendererManager : NSObject

/// Shared instance.
@property (class, nonatomic, readonly) FlutterRTCPiPBackgroundRendererManager *shared;

/// Register a video track for background rendering during PiP.
/// @param track The video track to register.
/// @param trackId The track ID.
- (void)registerTrack:(RTCVideoTrack *)track withTrackId:(NSString *)trackId;

/// Unregister a video track.
/// @param trackId The track ID to unregister.
- (void)unregisterTrackWithId:(NSString *)trackId;

/// Unregister all tracks.
- (void)unregisterAllTracks;

/// Get the number of registered tracks.
@property (nonatomic, readonly) NSUInteger registeredTrackCount;

@end

NS_ASSUME_NONNULL_END

