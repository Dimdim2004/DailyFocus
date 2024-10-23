//
//  Story.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import "Story.h"

@implementation Story
- (NSString *)description {
    return [NSString stringWithFormat:@"<Story: id = %ld, title = %@, images = %@, type = %ld, ga_prefix = %@>",
            (long)self.id,
            self.title,
            self.images,
            (long)self.type,
            self.ga_prefix];
}

@end
