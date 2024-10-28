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

@end
