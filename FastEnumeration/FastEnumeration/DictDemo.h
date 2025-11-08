//
//  DictDemo.h
//  FastEnumeration
//
//  Created by Sharker on 2025/6/2.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface DictDemo : NSObject
+ (void)test;
+ (void)test1;
@end

@interface RangeEnum : NSEnumerator
- (instancetype)initWithLength:(NSInteger)length;
- (NSEnumerator *)objectEnumerator;
@end

NS_ASSUME_NONNULL_END
