//
//  CommentViewController.h
//  JC知乎日报
//
//  Created by wjc on 2024/11/4.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class extraInfo;
@interface CommentViewController : UIViewController
@property (strong, nonatomic) extraInfo *info;
@property (strong, nonatomic) NSString *storyID;
@end



NS_ASSUME_NONNULL_END
