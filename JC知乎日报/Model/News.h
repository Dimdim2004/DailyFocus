//
//  News.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import <Foundation/Foundation.h>
#import "YYModel.h"
@class Story;
@class TopStory;
NS_ASSUME_NONNULL_BEGIN

@interface News : NSObject<YYModel>
@property (nonatomic, strong) NSString *date;                     // 日期
@property (nonatomic, strong) NSArray<Story *> *stories;          // 普通故事列表
@property (nonatomic, strong) NSArray<TopStory *> *top_stories;
@end

NS_ASSUME_NONNULL_END
