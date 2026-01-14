#import "FlutterRTCPiPVideoFrameDelegate.h"

@implementation FlutterRTCPiPManager

static FlutterRTCPiPManager *_shared = nil;

+ (FlutterRTCPiPManager *)shared {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _shared = [[FlutterRTCPiPManager alloc] init];
    });
    return _shared;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _activeTextureId = -1;
        _activeTrackId = nil;
        _isPipActive = NO;
    }
    return self;
}

- (void)notifyFrameAvailable:(RTCVideoFrame *)frame forTextureId:(int64_t)textureId {
    [self notifyFrameAvailable:frame forTextureId:textureId trackId:nil];
}

- (void)notifyFrameAvailable:(RTCVideoFrame *)frame forTextureId:(int64_t)textureId trackId:(NSString *)trackId {
    // Only forward frames if PiP is active
    if (!self.isPipActive) {
        return;
    }

    // Determine if this frame should be forwarded based on track ID or texture ID
    BOOL shouldForward = NO;

    if (self.activeTrackId != nil) {
        // Filter by track ID when set
        if (trackId != nil && [self.activeTrackId isEqualToString:trackId]) {
            shouldForward = YES;
        } else if (trackId == nil) {
            // Frame doesn't have a trackId, fall back to texture ID check
            shouldForward = (self.activeTextureId == -1 || self.activeTextureId == textureId);
        }
    } else {
        // No track ID filter, use texture ID
        shouldForward = (self.activeTextureId == -1 || self.activeTextureId == textureId);
    }

    if (!shouldForward) {
        return;
    }

    id<FlutterRTCPiPVideoFrameDelegate> delegate = self.delegate;
    if (delegate) {
        [delegate didReceiveVideoFrame:frame forTextureId:textureId];
    }
}

@end
