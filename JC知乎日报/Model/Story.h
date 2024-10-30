//
//  Story.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface Story : NSObject
@property (nonatomic, strong) NSArray<NSString *> *images;   // 图片 URL 数组
@property (nonatomic, assign) NSInteger type;                 // 类型
@property (nonatomic, assign) NSString *id;                   // 故事 ID
@property (nonatomic, strong) NSString *ga_prefix;            // GA 前缀
@property (nonatomic, strong) NSString *title;                // 故事标题
@property (nonatomic, strong) NSString *hint;                // 故事标题

@property (nonatomic, assign) BOOL isFavorited;
@property (nonatomic, assign) BOOL isLiked;
@end

NS_ASSUME_NONNULL_END
