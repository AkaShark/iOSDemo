//
//  DictDemo.m
//  FastEnumeration
//
//  Created by Sharker on 2025/6/2.
//

#import "DictDemo.h"

@implementation DictDemo
+ (void)test {
    /// Swift 与 OC 不一样啊 OC 的 for in 就是 key swift 是遍历的每个 key vlaue 对
    NSDictionary *dic = @{
        @"c": @"d",
        @"key1": @"value1",
        @"key2": @"value2",
        @"a": @"b",
        @"b": @"c",
    };
    
    // 他这个顺序 逆序 对于 dict 来说没啥吊用 完全是按照字典顺序来的
    [dic enumerateKeysAndObjectsWithOptions:NSEnumerationReverse usingBlock:^(NSString *  _Nonnull key, NSString *  _Nonnull obj, BOOL * _Nonnull stop) {
        NSLog(@"key: %@, value:%@", key, obj);
    }];
}

+ (void)test1 {
    NSArray *arr = @[@"1", @"2", @"3", @"4"];
    
    for (NSString *obj in [arr objectEnumerator]) {
        NSLog(@"%@", obj);
    }
    
    // 他说的并发好像不是真的并发。。。获取的 index 来看就是顺序遍历的
    [arr enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(id  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
//        NSLog(@"index: %ld, value:%@", idx, obj);
    }];
}

@end

@interface RangeEnum()
@property (nonatomic, assign) NSInteger index;
@property (nonatomic, assign) NSInteger len;
@end

@implementation RangeEnum

- (instancetype)initWithLength:(NSInteger)length {
    if (self = [super init]) {
        _len = length;
    }
    return self;
}

- (NSEnumerator *)objectEnumerator {
    return self;
}

- (id)nextObject {
    if (self.index < self.len) {
        return [NSNumber numberWithInteger:self.index++];
    } else {
        return nil;
    }
}


@end
