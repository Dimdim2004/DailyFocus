//
//  BottomView.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/27.
//

#import <UIKit/UIKit.h>
#import "BottomViewDelegate.h"

@class extraInfo;
NS_ASSUME_NONNULL_BEGIN

@interface BottomView : UIView
@property (strong, nonatomic) UIButton *back;
@property (strong, nonatomic) UIButton *like;
@property (strong, nonatomic) UIButton *comment;
@property (strong, nonatomic) UIButton *star;
@property (strong, nonatomic) UIStackView *stackView;
@property (strong, nonatomic) extraInfo *info;
@property (strong, nonatomic) NSMutableArray *isSelected;

@property (nonatomic, weak) id<BottomViewDelegate> delegate;
@end

NS_ASSUME_NONNULL_END
