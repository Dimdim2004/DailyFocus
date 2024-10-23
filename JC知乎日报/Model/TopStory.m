//
//  TopStory.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import "TopStory.h"

@implementation TopStory
- (NSString *)description {
    return [NSString stringWithFormat:@"<TopStory: id = %ld, title = %@, image = %@, type = %ld, ga_prefix = %@>，hint = %@",
            (long)self.id,
            self.title,
            self.image,
            (long)self.type,
            self.ga_prefix,self.hint];
}

@end
