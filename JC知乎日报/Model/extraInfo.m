//
//  extraInfo.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/27.
//

#import "extraInfo.h"

@implementation extraInfo
+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"longComments" : @"long_comments",
        @"shortComments" : @"short_comments",
    };
}

@end
