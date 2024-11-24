//
//  DBTool.m
//  JC知乎日报
//
//  Created by wjc on 2024/11/15.
//

#import "DBTool.h"
#import "extraInfo.h"
@interface DBTool ()
@property (strong, nonatomic) FMDatabase *db;
@end

@implementation DBTool

+ (instancetype)sharedManager {
    static DBTool *manager;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[DBTool alloc] init];
        [manager createDB];
        [manager createTab];
    });
    return manager;
}

- (void)createDB {
    NSString *docPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *fileName = [docPath stringByAppendingPathComponent:@"newsInfo.db"];
    NSLog(@"%@",docPath);
    self.db = [FMDatabase databaseWithPath:fileName];
    BOOL isSuccess = [self.db open];
    if (!isSuccess) {
        NSLog(@"打开数据库失败");
    }
}

- (void)createTab {
    [self createDB];
    NSString *sql = @"CREATE TABLE IF NOT EXISTS newsInfo ("
                    "id INTEGER PRIMARY KEY AUTOINCREMENT, "
                    "newsID TEXT UNIQUE, "
                    "isLiked INTEGER, "
                    "isFavorited INTEGER, "
                    "newsTopic TEXT, "
                    "newsIamge TEXT)";
    BOOL isSuccess = [self.db executeUpdate:sql];
    if (!isSuccess) {
        NSLog(@"数据表创建失败: %@", [self.db lastErrorMessage]);
    }
    [self.db close];
}

- (void)insertInfo:(extraInfo *)info {
    [self createDB];
    NSString *sql = @"INSERT OR REPLACE INTO newsInfo "
                    "(newsID, isLiked, isFavorited, newsTopic, newsIamge) "
                    "VALUES (?, ?, ?, ?, ?)";
    BOOL isSuccess = [self.db executeUpdate:sql,
                      info.newsID,
                      @(info.isLiked),
                      @(info.isFavorited),
                      info.newsTopic,
                      info.newsIamge];
    if (!isSuccess) {
        NSLog(@"数据插入或更新失败: %@", [self.db lastErrorMessage]);
    }
    [self.db close];
}

- (extraInfo *)fetchInfoForNewsID:(NSString *)newsID {
    [self createDB];
    NSString *sql = @"SELECT isLiked, isFavorited, newsTopic, newsIamge FROM newsInfo WHERE newsID = ?";
    FMResultSet *result = [self.db executeQuery:sql, newsID];
    extraInfo *info = nil;
    if ([result next]) {
        info = [[extraInfo alloc] init];
        info.newsID = newsID;
        info.isLiked = [result boolForColumn:@"isLiked"];
        info.isFavorited = [result boolForColumn:@"isFavorited"];
        info.newsTopic = [result stringForColumn:@"newsTopic"];
        info.newsIamge = [result stringForColumn:@"newsIamge"];
    } else {
        NSLog(@"未找到新闻 ID 为 %@ 的记录", newsID);
    }
    [self.db close];
    return info;
}

- (NSArray<extraInfo *> *)fetchStarInfo {
    [self createDB];
    NSString *sql = @"SELECT id, newsID, isLiked, isFavorited, newsTopic, newsIamge FROM newsInfo WHERE isFavorited = 1 ORDER BY id DESC";
    FMResultSet *result = [self.db executeQuery:sql];
    NSMutableArray<extraInfo *> *infoArray = [NSMutableArray array];
    while ([result next]) {
        extraInfo *info = [[extraInfo alloc] init];
        info.newsID = [result stringForColumn:@"newsID"];
        info.isLiked = [result boolForColumn:@"isLiked"];
        info.isFavorited = [result boolForColumn:@"isFavorited"];
        info.newsTopic = [result stringForColumn:@"newsTopic"];
        info.newsIamge = [result stringForColumn:@"newsIamge"];
        [infoArray addObject:info];
    }
    [self.db close];
    return infoArray;
}

- (void)deleteInfoForNewsID:(NSString *)newsID {
    [self createDB];
    NSString *sql = @"DELETE FROM newsInfo WHERE newsID = ?";
    BOOL isSuccess = [self.db executeUpdate:sql, newsID];
    if (isSuccess) {
        NSLog(@"删除新闻 ID %@ 的记录成功", newsID);
    } else {
        NSLog(@"删除记录失败: %@", [self.db lastErrorMessage]);
    }
    [self.db close];
}

@end
