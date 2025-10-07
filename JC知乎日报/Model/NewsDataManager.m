//
//  NewsDataManager.m
//  JC知乎日报
//
//  Created by wjc on 2025/9/7.
//

#import "NewsDataManager.h"
#import "Story.h"
#import "NSDate+Format.h"

@interface NewsDataManager ()
@property (nonatomic, strong) NSMutableArray<NSArray<Story *> *> *mutableAllNews;
@property (nonatomic, strong) dispatch_queue_t syncQueue;
@property (nonatomic, assign) NSInteger page;

@end

@implementation NewsDataManager




+ (instancetype)sharedManager {
    static NewsDataManager *manager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[NewsDataManager alloc] init];
        manager.mutableAllNews = [NSMutableArray array];
        manager.syncQueue = dispatch_queue_create("com.data.manager.queue", DISPATCH_QUEUE_SERIAL);
        manager.page = 0;
        
    });
    return manager;
}

- (NSArray<NSArray<Story *> *> *)allNews {
    __block NSArray *copyArray = nil;
    dispatch_sync(self.syncQueue, ^{
        copyArray = [self.mutableAllNews copy]; // 返回不可变副本
    });
    return copyArray;
}

- (void)addNews:(NSArray<Story *> *)news {
    if (!news) return;
    dispatch_async(self.syncQueue, ^{
        [self.mutableAllNews addObject:news];
    });
}

-(NSString *)fetchDate {
    self.page++;
    return [NSDate formattedDateStringWithyyyyMMdd:self.page];
}

- (void)clearNews {
    dispatch_async(self.syncQueue, ^{
        [self.mutableAllNews removeAllObjects];
    });
}


@end
