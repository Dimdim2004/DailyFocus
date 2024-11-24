//
//  ReplyTo.m
//  JC知乎日报
//
//  Created by wjc on 2024/11/4.
//

#import "ReplyTo.h"

@implementation ReplyTo

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"replyId" : @"id"};
}

@end

