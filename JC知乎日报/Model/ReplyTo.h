//
//  ReplyTo.h
//  JC知乎日报
//
//  Created by wjc on 2024/11/4.
//

#import <Foundation/Foundation.h>
#import "YYModel.h"
NS_ASSUME_NONNULL_BEGIN

@interface ReplyTo : NSObject<YYModel>
@property (nonatomic, copy) NSString *content;
@property (nonatomic, assign) NSInteger status;
@property (nonatomic, assign) NSInteger replyId;
@property (nonatomic, copy) NSString *author;
@end

NS_ASSUME_NONNULL_END
