//
//  headerView.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/25.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface DataHeaderView : UIView

@property (assign, nonatomic) NSInteger section;
@property (strong, nonatomic)UILabel *label;
@property (strong, nonatomic)UIView *view;
@end

NS_ASSUME_NONNULL_END
