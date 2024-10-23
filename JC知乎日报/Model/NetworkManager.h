//
//  NetworkManager.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import "AFHTTPSessionManager.h"
@class News;
NS_ASSUME_NONNULL_BEGIN

@interface NetworkManager : AFHTTPSessionManager
+(instancetype)sharedManager;

- (void)fetchLatestNewsWithCompletion:(void (^)(News *response, NSError *error))completion;
@end

NS_ASSUME_NONNULL_END
