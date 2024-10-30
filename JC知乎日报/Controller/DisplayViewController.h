//
//  DisplayViewController.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/28.
//

#import <UIKit/UIKit.h>
@class Story;
NS_ASSUME_NONNULL_BEGIN

@interface DisplayViewController : UIViewController
@property (strong, nonatomic) NSString* date;
@property (assign, nonatomic) NSInteger section;
@property (assign, nonatomic) NSInteger index;
@property (strong, nonatomic) NSMutableArray *data;
@end

NS_ASSUME_NONNULL_END
