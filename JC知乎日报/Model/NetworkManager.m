//
//  NetworkManager.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import "NetworkManager.h"
#import "YYModel.h"
#import "DetailNews.h"
#import "Story.h"
#import "News.h"
#import "extraInfo.h"

@implementation NetworkManager

+(instancetype)sharedManager {
    static NetworkManager *sharedManager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        // 初始化 AFHTTPSessionManager 并进行一些全局配置
        sharedManager = [NetworkManager manager];
        
        sharedManager.requestSerializer.timeoutInterval = 30;
        
        sharedManager.requestSerializer = [AFJSONRequestSerializer serializer];

        sharedManager.responseSerializer = [AFJSONResponseSerializer serializer];
    });
    
    return sharedManager;
}

- (void)fetchLatestNewsWithCompletion:(void (^)(News *response, NSError *error))completion {
    NSString *url = @"https://news-at.zhihu.com/api/4/stories/latest";
    
    // 发起 GET 请求
    [self GET:url parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
        // 使用 YYModel 解析 JSON 数据
        News *newsResponse = [News yy_modelWithJSON:responseObject];
        
        // 返回解析后的模型
        if (completion) {
            completion(newsResponse, nil);
        }
        
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        // 返回错误信息
        if (completion) {
            completion(nil, error);
        }
    }];
}
- (void)fetchNewsBeforeDate:(NSString *)date completion:(void (^)(News *response, NSError *error))completion {
    NSString *urlString = [NSString stringWithFormat:@"https://news-at.zhihu.com/api/4/stories/before/%@", date];
    
    [self GET:urlString parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
        // 使用 YYModel 解析 JSON 数据
        News *newsResponse = [News yy_modelWithJSON:responseObject];
        
        if (completion) {
            completion(newsResponse, nil);
        }
        
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        if (completion) {
            completion(nil, error);
        }
    }];
}

- (void)fetchNewsDetail:(NSString *)newsID completion:(void (^)(DetailNews *news, NSError *error))completion {
    NSString *urlString = [NSString stringWithFormat:@"https://news-at.zhihu.com/api/4/news/%@", newsID];
    [self GET:urlString parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        DetailNews *news = [DetailNews yy_modelWithJSON:responseObject];
        if(completion) {
            completion(news, nil);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        if (completion) {
            completion(nil, error);
        }
    }];
}
- (void)fetchDataNews:(NSString *)data completion:(void (^)(NSArray<Story *> *news, NSError *error))completion {
    NSString *urlString = [NSString stringWithFormat:@"https://news-at.zhihu.com/api/4/news/before/%@", data];
    [self GET:urlString parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        if(completion) {
            NSArray *arr = responseObject[@"stories"];
            NSMutableArray *stories = [NSMutableArray array];
            for (NSDictionary *dict in arr) {
                Story *story = [Story yy_modelWithDictionary:dict];
                [stories addObject:story];
            }
            completion(stories,nil);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        if(completion) {
            completion(nil,error);
        }
    }];
    
}

- (void)fetchNewsExtraInfo:(NSString *)ID completion:(void (^)(extraInfo *info, NSError *error))completion {
    NSString *urlString = [NSString stringWithFormat:@"https://news-at.zhihu.com/api/4/story-extra/%@", ID];
    [self GET:urlString parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        if(completion) {
            extraInfo *info = [extraInfo yy_modelWithJSON:responseObject];
            completion(info,nil);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        if(completion) {
            completion(nil,error);
        }
    }];
    
}
@end
