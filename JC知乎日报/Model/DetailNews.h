//
//  DetailNews.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/24.
//

#import <Foundation/Foundation.h>
#import "YYModel.h"
NS_ASSUME_NONNULL_BEGIN

@interface DetailNews : NSObject<YYModel>
@property (nonatomic, copy) NSString *title;          // 标题
@property (nonatomic, copy) NSString *body;           // 正文内容
@property (nonatomic, copy) NSString *imageURL;       // 主图链接
@property (nonatomic, copy) NSString *newsID;       // 分享链接
@property (nonatomic, copy) NSString *originURL;      // 原文链接
@property (nonatomic, strong) NSArray *images;        // 其他图像链接
@property (nonatomic, copy) NSString *imageHue;       // 图像色调
@end

NS_ASSUME_NONNULL_END
