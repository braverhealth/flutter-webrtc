#import "FlutterRTCPiPBackgroundRenderer.h"
#import "FlutterRTCPiPVideoFrameDelegate.h"

#pragma mark - FlutterRTCPiPBackgroundRenderer

@interface FlutterRTCPiPBackgroundRenderer ()
@property (nonatomic, weak) RTCVideoTrack *videoTrack;
@end

@implementation FlutterRTCPiPBackgroundRenderer

- (instancetype)initWithTrackId:(NSString *)trackId {
    self = [super init];
    if (self) {
        _trackId = [trackId copy];
    }
    return self;
}

- (void)attachToTrack:(RTCVideoTrack *)track {
    if (_videoTrack == track) {
        return;
    }

    [self detach];
    _videoTrack = track;

    if (track) {
        [track addRenderer:self];
    }
}

- (void)detach {
    if (_videoTrack) {
        [_videoTrack removeRenderer:self];
        _videoTrack = nil;
    }
}

- (void)dealloc {
    [self detach];
}

#pragma mark - RTCVideoRenderer

- (void)setSize:(CGSize)size {
    // Size changes are not needed for background rendering
}

- (void)renderFrame:(RTCVideoFrame *)frame {
    // Forward the frame to the PiP manager with a special texture ID (-999)
    [[FlutterRTCPiPManager shared] notifyFrameAvailable:frame forTextureId:-999 trackId:_trackId];
}

@end

#pragma mark - FlutterRTCPiPBackgroundRendererManager

@interface FlutterRTCPiPBackgroundRendererManager ()
@property (nonatomic, strong) NSMutableDictionary<NSString *, FlutterRTCPiPBackgroundRenderer *> *renderers;
@property (nonatomic, strong) dispatch_queue_t queue;
@end

@implementation FlutterRTCPiPBackgroundRendererManager

+ (FlutterRTCPiPBackgroundRendererManager *)shared {
    static FlutterRTCPiPBackgroundRendererManager *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[FlutterRTCPiPBackgroundRendererManager alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _renderers = [NSMutableDictionary dictionary];
        _queue = dispatch_queue_create("com.braver.pip.background.renderer", DISPATCH_QUEUE_SERIAL);
    }
    return self;
}

- (void)registerTrack:(RTCVideoTrack *)track withTrackId:(NSString *)trackId {
    if (!track || !trackId) {
        return;
    }

    dispatch_async(_queue, ^{
        if (self.renderers[trackId] != nil) {
            return;
        }

        FlutterRTCPiPBackgroundRenderer *renderer = [[FlutterRTCPiPBackgroundRenderer alloc] initWithTrackId:trackId];
        [renderer attachToTrack:track];
        self.renderers[trackId] = renderer;
    });
}

- (void)unregisterTrackWithId:(NSString *)trackId {
    if (!trackId) {
        return;
    }

    dispatch_async(_queue, ^{
        FlutterRTCPiPBackgroundRenderer *renderer = self.renderers[trackId];
        if (renderer) {
            [renderer detach];
            [self.renderers removeObjectForKey:trackId];
        }
    });
}

- (void)unregisterAllTracks {
    dispatch_async(_queue, ^{
        for (FlutterRTCPiPBackgroundRenderer *renderer in self.renderers.allValues) {
            [renderer detach];
        }
        [self.renderers removeAllObjects];
    });
}

- (NSUInteger)registeredTrackCount {
    __block NSUInteger count = 0;
    dispatch_sync(_queue, ^{
        count = self.renderers.count;
    });
    return count;
}

@end

