//
//  NetworkManager.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import "AFHTTPSessionManager.h"
@class News, DetailNews, Story, extraInfo, LongComment, ShortComment;
NS_ASSUME_NONNULL_BEGIN

@interface NetworkManager : AFHTTPSessionManager
@property (nonatomic, strong) NSString *str;
+(instancetype)sharedManager;

- (void)fetchLatestNewsWithCompletion:(void (^)(News *response, NSError *error))completion;
- (void)fetchNewsBeforeDate:(NSString *)date completion:(void (^)(News *response, NSError *error))completion;
- (void)fetchNewsDetail:(NSString *)newsID completion:(void (^)(DetailNews *news, NSError *error))completion;
- (void)fetchDataNews:(NSString *)data completion:(void (^)(NSArray<Story *> *news, NSError *error))completion;
- (void)fetchNewsExtraInfo:(NSString *)ID completion:(void (^)(extraInfo *info, NSError *error))completion;
- (void)fetchLongCommentsForNewsID:(NSString *)ID completion:(void (^)(NSMutableArray<LongComment *> *comments, NSError *error))completion;
- (void)fetchShortCommentsForNewsID:(NSString *)ID completion:(void (^)(NSMutableArray<LongComment *> *comments, NSError *error))completion;
@end

NS_ASSUME_NONNULL_END
