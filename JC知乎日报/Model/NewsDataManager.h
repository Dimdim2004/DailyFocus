//
//  NewsDataManager.h
//  JC知乎日报
//
//  Created by wjc on 2025/9/7.
//

#import <Foundation/Foundation.h>
@class Story;

@interface NewsDataManager : NSObject

@property (nonatomic, strong, readonly) NSArray<NSArray<Story *> *> *allNews;

+ (instancetype)sharedManager;
- (void)addNews:(NSArray<Story *> *)news;
- (void)clearNews;
- (NSString *)fetchDate;

@end
