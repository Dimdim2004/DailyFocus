//
//  TopStoryViewController.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/29.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class TopStory;
@interface TopStoryViewController : UIViewController
@property (strong, nonatomic) NSMutableArray<TopStory *> *data;
@property (assign, nonatomic) NSString* ID;

-(void)setoffSet;
@end

NS_ASSUME_NONNULL_END
