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
#import "LongComment.h"
#import "ShortComment.h"


@implementation NetworkManager

+(instancetype)sharedManager {
    static NetworkManager *sharedManager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedManager = [NetworkManager manager];
        
        sharedManager.requestSerializer = [AFJSONRequestSerializer serializer];
        sharedManager.requestSerializer.timeoutInterval = 30;
        sharedManager.requestSerializer.cachePolicy = NSURLRequestUseProtocolCachePolicy; // 默认缓存策略

        sharedManager.responseSerializer = [AFJSONResponseSerializer serializer];
    });
    
    return sharedManager;
}

- (void)fetchLatestNewsWithCompletion:(void (^)(News *response, NSError *error))completion {
    NSString *urlString = @"https://news-at.zhihu.com/api/4/stories/latest";
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
       
   
   
    
    [self GET:urlString parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        NSDictionary *userInfo = @{@"cachedDate": [NSDate date]};
        NSData *data = [NSJSONSerialization dataWithJSONObject:responseObject options:0 error:nil];
        NSCachedURLResponse *newCache = [[NSCachedURLResponse alloc] initWithResponse:task.response data:data userInfo:userInfo storagePolicy:NSURLCacheStorageAllowed];
        [[NSURLCache sharedURLCache] storeCachedResponse:newCache forRequest:request];
                
                
        News *newsResponse = [News yy_modelWithJSON:responseObject];
        
        if (completion) {
            completion(newsResponse, nil);
        }
        
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSCachedURLResponse *cachedResponse = [[NSURLCache sharedURLCache] cachedResponseForRequest:request];
        if (cachedResponse) {
            NSDictionary *userInfo = cachedResponse.userInfo;
            NSDate *cachedDate = userInfo[@"cachedDate"];
            NSTimeInterval cacheAge = [[NSDate date] timeIntervalSinceDate:cachedDate];
            News *newsResponse = [News yy_modelWithJSON:cachedResponse.data];
            if (completion) {
                completion(newsResponse, nil);
            }
            return;
         }
        if (completion) {
            
            completion(nil, error);
    
        }
    }];
}
- (void)fetchNewsBeforeDate:(NSString *)date completion:(void (^)(News *response, NSError *error))completion {
    NSString *urlString = [NSString stringWithFormat:@"https://news-at.zhihu.com/api/4/stories/before/%@", date];
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    
    
        
    
    [self GET:urlString parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        
        News *newsResponse = [News yy_modelWithJSON:responseObject];
        
        if (completion) {
            completion(newsResponse, nil);
        }
        
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSCachedURLResponse *cachedResponse = [[NSURLCache sharedURLCache] cachedResponseForRequest:request];
        if (cachedResponse) {
            
            NSDictionary *userInfo = cachedResponse.userInfo;
            NSDate *cachedDate = userInfo[@"cachedDate"];
            NSTimeInterval cacheAge = [[NSDate date] timeIntervalSinceDate:cachedDate];
                News *newsResponse = [News yy_modelWithJSON:cachedResponse.data];
                if (completion) {
                    completion(newsResponse, nil);
                }
                return;
        }
        
        if (completion) {
            completion(nil, error);
        }
    }];
}

- (void)fetchNewsDetail:(NSString *)newsID completion:(void (^)(DetailNews *news, NSError *error))completion {
    NSString *urlString = [NSString stringWithFormat:@"https://news-at.zhihu.com/api/4/news/%@", newsID];
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    
    [self GET:urlString parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        DetailNews *news = [DetailNews yy_modelWithJSON:responseObject];
        if(completion) {
            NSDictionary *userInfo = @{@"cachedDate": [NSDate date]};
            NSData *data = [NSJSONSerialization dataWithJSONObject:responseObject options:0 error:nil];
            NSCachedURLResponse *newCache = [[NSCachedURLResponse alloc] initWithResponse:task.response data:data userInfo:userInfo storagePolicy:NSURLCacheStorageAllowed];
            [[NSURLCache sharedURLCache] storeCachedResponse:newCache forRequest:request];
            completion(news, nil);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSCachedURLResponse *cachedResponse = [[NSURLCache sharedURLCache] cachedResponseForRequest:request];
        if (cachedResponse) {
            NSDictionary *userInfo = cachedResponse.userInfo;
            NSDate *cachedDate = userInfo[@"cachedDate"];
            NSTimeInterval cacheAge = [[NSDate date] timeIntervalSinceDate:cachedDate];
            
            // 如果缓存小于 60 秒，直接使用缓存
            if (cacheAge < 60) {
                DetailNews *newsResponse = [DetailNews yy_modelWithJSON:cachedResponse.data];
                if (completion) {
                    completion(newsResponse, nil);
                }
                return;
            }
        }
        
        if (completion) {
            completion(nil, error);
        }
    }];
}
- (void)fetchDataNews:(NSString *)data completion:(void (^)(NSArray<Story *> *news, NSError *error))completion {
    NSString *urlString = [NSString stringWithFormat:@"https://news-at.zhihu.com/api/4/news/before/%@", data];
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    
    // 检查缓存
    
    
    // 无效缓存或未缓存时，执行网络请求
    [self GET:urlString parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        NSArray *arr = responseObject[@"stories"];
        NSMutableArray *stories = [NSMutableArray array];
        for (NSDictionary *dict in arr) {
            Story *story = [Story yy_modelWithDictionary:dict];
            [stories addObject:story];
        }
        // 缓存新数据
        NSDictionary *userInfo = @{@"cachedDate": [NSDate date]};
        NSData *data = [NSJSONSerialization dataWithJSONObject:responseObject options:0 error:nil];
        NSCachedURLResponse *newCache = [[NSCachedURLResponse alloc] initWithResponse:task.response data:data userInfo:userInfo storagePolicy:NSURLCacheStorageAllowed];
        [[NSURLCache sharedURLCache] storeCachedResponse:newCache forRequest:request];
        
        if (completion) {
            completion(stories, nil);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSCachedURLResponse *cachedResponse = [[NSURLCache sharedURLCache] cachedResponseForRequest:request];
        if (cachedResponse) {
            NSDictionary *userInfo = cachedResponse.userInfo;
            NSDate *cachedDate = userInfo[@"cachedDate"];
            NSTimeInterval cacheAge = [[NSDate date] timeIntervalSinceDate:cachedDate];
            
            // 使用有效缓存
            if (cacheAge < 60) {
                NSData *data = cachedResponse.data;
                NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
                NSArray *arr = json[@"stories"];
                NSMutableArray *stories = [NSMutableArray array];
                for (NSDictionary *dict in arr) {
                    Story *story = [Story yy_modelWithDictionary:dict];
                    [stories addObject:story];
                }
                if (completion) {
                    completion(stories, nil);
                }
                return;
            }
        }
        
        if (completion) {
            completion(nil, error);
        }
    }];
}


- (void)fetchNewsExtraInfo:(NSString *)ID completion:(void (^)(extraInfo *info, NSError *error))completion {
    NSString *urlString = [NSString stringWithFormat:@"https://news-at.zhihu.com/api/4/story-extra/%@", ID];
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    
    // 无缓存时执行网络请求
    [self GET:urlString parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        extraInfo *info = [extraInfo yy_modelWithJSON:responseObject];
        // 缓存新数据
        NSData *data = [NSJSONSerialization dataWithJSONObject:responseObject options:0 error:nil];
        NSCachedURLResponse *newCache = [[NSCachedURLResponse alloc] initWithResponse:task.response data:data userInfo:nil storagePolicy:NSURLCacheStorageAllowed];
        [[NSURLCache sharedURLCache] storeCachedResponse:newCache forRequest:request];
        
        if (completion) {
            completion(info, nil);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSCachedURLResponse *cachedResponse = [[NSURLCache sharedURLCache] cachedResponseForRequest:request];
        if (cachedResponse) {
            NSData *data = cachedResponse.data;
            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            extraInfo *info = [extraInfo yy_modelWithJSON:json];
            if (completion) {
                completion(info, nil);
            }
            return;
        }
        if (completion) {
            completion(nil, error);
        }
    }];
}


- (void)fetchLongCommentsForNewsID:(NSString *)ID completion:(void (^)(NSMutableArray<LongComment *> *comments, NSError *error))completion {
    NSString *urlString = [NSString stringWithFormat:@"https://news-at.zhihu.com/api/4/story/%@/long-comments", ID];
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];

    
    
    // 执行网络请求
    [self GET:urlString parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        NSMutableArray *comments = [NSArray yy_modelArrayWithClass:[LongComment class] json:responseObject[@"comments"]];
        // 缓存新数据
        NSData *data = [NSJSONSerialization dataWithJSONObject:responseObject options:0 error:nil];
        NSCachedURLResponse *newCache = [[NSCachedURLResponse alloc] initWithResponse:task.response data:data userInfo:nil storagePolicy:NSURLCacheStorageAllowed];
        [[NSURLCache sharedURLCache] storeCachedResponse:newCache forRequest:request];
        
        if (completion) {
            completion(comments, nil);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSCachedURLResponse *cachedResponse = [[NSURLCache sharedURLCache] cachedResponseForRequest:request];
        if (cachedResponse) {
            NSData *data = cachedResponse.data;
            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            NSMutableArray *comments = [NSArray yy_modelArrayWithClass:[LongComment class] json:json[@"comments"]];
            if (completion) {
                completion(comments, nil);
            }
            return;
        }
        if (completion) {
            completion(nil, error);
        }
    }];
}


- (void)fetchShortCommentsForNewsID:(NSString *)ID completion:(void (^)(NSMutableArray<LongComment *> *comments, NSError *error))completion {
    NSString *urlString = [NSString stringWithFormat:@"https://news-at.zhihu.com/api/4/story/%@/short-comments", ID];
    NSURL *url = [NSURL URLWithString:urlString];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    
    
    
    // 执行网络请求
    [self GET:urlString parameters:nil headers:nil progress:nil success:^(NSURLSessionDataTask * _Nonnull task, id  _Nullable responseObject) {
        NSMutableArray *comments = [NSArray yy_modelArrayWithClass:[LongComment class] json:responseObject[@"comments"]];
        // 缓存新数据
        NSData *data = [NSJSONSerialization dataWithJSONObject:responseObject options:0 error:nil];
        NSCachedURLResponse *newCache = [[NSCachedURLResponse alloc] initWithResponse:task.response data:data userInfo:nil storagePolicy:NSURLCacheStorageAllowed];
        [[NSURLCache sharedURLCache] storeCachedResponse:newCache forRequest:request];
        
        if (completion) {
            completion(comments, nil);
        }
    } failure:^(NSURLSessionDataTask * _Nullable task, NSError * _Nonnull error) {
        NSCachedURLResponse *cachedResponse = [[NSURLCache sharedURLCache] cachedResponseForRequest:request];
        if (cachedResponse) {
            NSData *data = cachedResponse.data;
            NSDictionary *json = [NSJSONSerialization JSONObjectWithData:data options:0 error:nil];
            NSMutableArray *comments = [NSArray yy_modelArrayWithClass:[LongComment class] json:json[@"comments"]];
            if (completion) {
                completion(comments, nil);
            }
            return;
        }
        if (completion) {
            completion(nil, error);
        }
    }];
}


//- (void)showAlertForRetryWithMessage:(NSString *)message retryHandler:(void (^)(void))retryHandler {
//    dispatch_async(dispatch_get_main_queue(), ^{
//        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"网络错误"
//                                                                       message:message
//                                                                preferredStyle:UIAlertControllerStyleAlert];
//        UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"OK"
//                                                           style:UIAlertActionStyleDefault
//                                                         handler:^(UIAlertAction * _Nonnull action) {
//            if (retryHandler) {
//                retryHandler();
//            }
//        }];
//        UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"取消"
//                                                               style:UIAlertActionStyleCancel
//                                                             handler:nil];
//        
//        [alert addAction:okAction];
//        [alert addAction:cancelAction];
//        
//        // 找到当前的根视图控制器来显示弹窗
//        UIWindow *window = UIApplication.sharedApplication.keyWindow;
//        UIViewController *rootViewController = window.rootViewController;
//        [rootViewController presentViewController:alert animated:YES completion:nil];
//    });
//}
@end
