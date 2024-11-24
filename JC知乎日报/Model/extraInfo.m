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

- (id)copyWithZone:(NSZone *)zone {
    extraInfo *copy = [[[self class] allocWithZone:zone] init];
    copy.newsID = [self.newsID copy];
    copy.isLiked = self.isLiked;
    copy.isFavorited = self.isFavorited;
    copy.comments = self.comments;
    copy.popularity = self.popularity;
    copy.newsTopic = [self.newsTopic copy];
    copy.newsIamge = [self.newsIamge copy];
    return copy;
}

@end
