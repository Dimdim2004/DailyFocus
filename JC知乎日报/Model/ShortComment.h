//
//  ShortComment.h
//  JC知乎日报
//
//  Created by wjc on 2024/11/3.
//

#import <Foundation/Foundation.h>
#import "YYModel.h"
@class ReplyTo;
NS_ASSUME_NONNULL_BEGIN

@interface ShortComment : NSObject<YYModel>
@property (nonatomic, copy) NSString *author;
@property (nonatomic, copy) NSString *content;
@property (nonatomic, copy) NSString *avatar;
@property (nonatomic, assign) NSInteger commentId;
@property (nonatomic, assign) NSInteger likes;
@property (nonatomic, assign) NSTimeInterval time;
@property (nonatomic, strong) ReplyTo *replyTo;
@property (nonatomic, assign) BOOL isLike;

@property (nonatomic, assign) BOOL isExpanded;
@end

NS_ASSUME_NONNULL_END
