//
//  ShortComment.m
//  JC知乎日报
//
//  Created by wjc on 2024/11/3.
//

#import "ShortComment.h"

@implementation ShortComment

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"commentId" : @"id",
             @"replyTo" : @"reply_to"
    
    };
}

- (BOOL)modelCustomTransformFromDictionary:(NSDictionary *)dic {
    self.isLike = NO;
    self.isExpanded = NO;
    return YES;
}

@end
