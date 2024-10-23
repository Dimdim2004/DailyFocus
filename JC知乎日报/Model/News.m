//
//  News.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import "News.h"
#import "Story.h"
#import "TopStory.h"

@implementation News

+(NSDictionary<NSString *,id> *)modelContainerPropertyGenericClass {
    return @{
            @"stories": [Story class],
            @"top_stories": [TopStory class]
        };
}
- (NSString *)description {
    return [NSString stringWithFormat:@"<News: date = %@, stories = %@, top_stories = %@>",
            self.date,
            self.stories,
            self.top_stories];
}

@end
