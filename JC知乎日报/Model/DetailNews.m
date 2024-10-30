//
//  DetailNews.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/24.
//

#import "DetailNews.h"

@implementation DetailNews
+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"imageURL": @"image",
        @"newsID": @"id",
        @"originURL": @"url",
        @"imageHue": @"image_hue"
    };
}
- (NSString *)description {
    NSMutableString *descriptionString = [NSMutableString stringWithFormat:@"<%@: %p>\n", NSStringFromClass([self class]), self];
    [descriptionString appendFormat:@"Title: %@\n", self.title];
    [descriptionString appendFormat:@"Image URL: %@\n", self.imageURL];
    [descriptionString appendFormat:@"News ID: %@\n", self.newsID];
    [descriptionString appendFormat:@"Origin URL: %@\n", self.originURL];
    [descriptionString appendFormat:@"Images: %@\n", self.images];
    [descriptionString appendFormat:@"Image Hue: %@\n", self.imageHue];
    return [descriptionString copy];
}
@end
