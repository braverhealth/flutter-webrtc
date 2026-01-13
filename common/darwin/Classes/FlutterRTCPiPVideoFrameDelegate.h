#import <Foundation/Foundation.h>
#import <WebRTC/RTCVideoFrame.h>

NS_ASSUME_NONNULL_BEGIN

/// Protocol for receiving video frames for Picture-in-Picture display.
/// Implement this protocol in your app to receive video frames from WebRTC
/// and display them in a PiP window.
@protocol FlutterRTCPiPVideoFrameDelegate <NSObject>

/// Called when a new video frame is available for PiP display.
/// @param frame The video frame to display.
/// @param textureId The texture ID of the renderer that produced this frame.
- (void)didReceiveVideoFrame:(RTCVideoFrame *)frame forTextureId:(int64_t)textureId;

@end

/// Manager for PiP video frame delegates.
/// Use this class to register a delegate that will receive video frames
/// from a specific texture ID for PiP display.
@interface FlutterRTCPiPManager : NSObject

/// Shared instance of the PiP manager.
@property (class, nonatomic, readonly) FlutterRTCPiPManager *shared;

/// The delegate that will receive video frames.
@property (nonatomic, weak, nullable) id<FlutterRTCPiPVideoFrameDelegate> delegate;

/// The texture ID to forward frames from. Set to -1 to forward from any texture.
@property (nonatomic) int64_t activeTextureId;

/// The track ID of the active speaker. When set, only frames from this track will be forwarded.
@property (nonatomic, copy, nullable) NSString *activeTrackId;

/// Whether PiP mode is currently active and should receive frames.
@property (nonatomic) BOOL isPipActive;

/// Notify the delegate of a new video frame if conditions are met.
/// @param frame The video frame.
/// @param textureId The texture ID of the renderer.
- (void)notifyFrameAvailable:(RTCVideoFrame *)frame forTextureId:(int64_t)textureId;

/// Notify the delegate of a new video frame with track ID information.
/// @param frame The video frame.
/// @param textureId The texture ID of the renderer.
/// @param trackId The track ID of the video track.
- (void)notifyFrameAvailable:(RTCVideoFrame *)frame forTextureId:(int64_t)textureId trackId:(NSString * _Nullable)trackId;

@end

NS_ASSUME_NONNULL_END
