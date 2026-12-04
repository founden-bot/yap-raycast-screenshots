// A virtual Retina display (1600x1000 points, 3200x2000 pixels) kept alive while this process runs,
// so Raycast draws at 2x on a runner whose real screen has no HiDPI mode. Uses CoreGraphics' CGVirtualDisplay classes.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
@interface NSObject (VD)
- (id)initWithDescriptor:(id)d;
- (BOOL)applySettings:(id)s;
- (id)initWithWidth:(NSUInteger)w height:(NSUInteger)h refreshRate:(double)r;
- (CGDirectDisplayID)displayID;
@end
int main(int argc, char **argv) {
  @autoreleasepool {
    id d = [[NSClassFromString(@"CGVirtualDisplayDescriptor") alloc] init];
    [d setValue:@"Shots" forKey:@"name"];
    [d setValue:@3200 forKey:@"maxPixelsWide"];
    [d setValue:@2000 forKey:@"maxPixelsHigh"];
    [d setValue:[NSValue valueWithSize:NSMakeSize(345, 216)] forKey:@"sizeInMillimeters"];
    [d setValue:@0x1234 forKey:@"productID"];
    [d setValue:@0x3456 forKey:@"vendorID"];
    [d setValue:@1 forKey:@"serialNum"];
    [d setValue:dispatch_get_main_queue() forKey:@"queue"];
    id v = [[NSClassFromString(@"CGVirtualDisplay") alloc] initWithDescriptor:d];
    id s = [[NSClassFromString(@"CGVirtualDisplaySettings") alloc] init];
    [s setValue:@1 forKey:@"hiDPI"];
    id m = [[NSClassFromString(@"CGVirtualDisplayMode") alloc] initWithWidth:1600 height:1000 refreshRate:60];
    [s setValue:@[m] forKey:@"modes"];
    BOOL ok = [v applySettings:s];
    printf("virtual display %u applied %d\n", [v displayID], ok);
    fflush(stdout);
    [[NSRunLoop mainRunLoop] run];
  }
  return 0;
}
