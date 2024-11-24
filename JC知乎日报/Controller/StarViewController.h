//
//  StarViewController.h
//  JC知乎日报
//
//  Created by wjc on 2024/11/17.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class extraInfo;
@interface StarViewController : UIViewController
@property (strong, nonatomic) NSArray<extraInfo *> *data;
@property (assign, nonatomic) NSInteger index;
@end

NS_ASSUME_NONNULL_END
