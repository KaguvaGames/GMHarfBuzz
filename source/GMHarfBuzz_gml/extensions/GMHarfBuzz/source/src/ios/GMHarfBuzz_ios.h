#import <Foundation/Foundation.h>
#import "ios/GMHarfBuzzInternal_ios.h"

// All else in the library is hidden (hide_symbols.sh)
__attribute__((visibility("default")))
@interface GMHarfBuzz : GMHarfBuzzInternal
@end
