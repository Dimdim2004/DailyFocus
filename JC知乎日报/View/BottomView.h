//
//  BottomView.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/27.
//

#import <UIKit/UIKit.h>
@class extraInfo;
NS_ASSUME_NONNULL_BEGIN

@interface BottomView : UIView
@property (strong, nonatomic) UIButton *back;
@property (strong, nonatomic) UIButton *like;
@property (strong, nonatomic) UIButton *comment;
@property (strong, nonatomic) UIButton *star;
@property (strong, nonatomic) UIStackView *stackView;
@property (strong, nonatomic) extraInfo *info;
@end

NS_ASSUME_NONNULL_END
