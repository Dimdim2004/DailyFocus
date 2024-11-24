//
//  BottomView.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/27.
//

#import "BottomView.h"
#import "extraInfo.h"
#import "BottomViewDelegate.h"

#import "Masonry.h"
#import "DBTool.h"
@implementation BottomView
- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

-(void)setInfo:(extraInfo *)info {
    _info = info;
    NSLog(@"%ld",info.popularity);
    [self.like setTitle:[NSString stringWithFormat:@"%ld",info.popularity] forState:UIControlStateNormal];
    [self.like setSelected:info.isLiked];
    [self.star setSelected:info.isFavorited];
    [self.like setTitle:[NSString stringWithFormat:@"%ld",info.popularity + 1] forState:UIControlStateSelected];
    [self.comment setTitle:[NSString stringWithFormat:@"%ld",info.comments] forState:UIControlStateNormal]  ;
}

-(void)setupView {
    self.backgroundColor = [UIColor colorWithRed:246.0 / 256.0 green:246.0 / 256.0 blue:246.0 / 256.0 alpha:1];
    
    self.stackView = [[UIStackView alloc] init];
    self.stackView.axis = UILayoutConstraintAxisHorizontal;
    self.stackView.distribution = UIStackViewDistributionEqualSpacing;
    self.stackView.alignment = UIStackViewAlignmentLeading;
    [self addSubview: self.stackView];
    
    [self.stackView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(20);
        make.right.equalTo(self).offset(-35);
        make.top.equalTo(self).offset(15);
        make.height.equalTo(@30);
    }];
    
    self.like = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.like setImage:[UIImage imageNamed:@"dianzan-2.png"] forState:UIControlStateNormal];
    [self.like setImage:[UIImage imageNamed:@"dianzan.png"] forState:UIControlStateSelected];
    
    [self.like setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    self.like.titleEdgeInsets = UIEdgeInsetsMake(-12, -12, 0, 0);
    self.like.titleLabel.font = [UIFont systemFontOfSize:12];

    [self.like setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
    [self.like addTarget:self action:@selector(clicklike:) forControlEvents:UIControlEventTouchUpInside];
    
    self.star = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.star setImage:[UIImage imageNamed:@"shoucang.png"] forState:UIControlStateNormal];
    [self.star setImage:[UIImage imageNamed:@"shoucang-2.png"] forState:UIControlStateSelected];
    [self.star addTarget:self action:@selector(clickStar:) forControlEvents:UIControlEventTouchUpInside];
    
    self.comment = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.comment setImage:[UIImage imageNamed:@"pinglun.jpg"] forState:UIControlStateNormal];
    self.comment.titleEdgeInsets = UIEdgeInsetsMake(-15, 0, 0, 0);
    self.comment.titleLabel.font = [UIFont systemFontOfSize:12];
    [self.comment setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
    
    self.back = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.back setImage:[UIImage imageNamed:@"zuojiantou.png"] forState:UIControlStateNormal];
    
    [self.stackView addArrangedSubview:self.back];
    [self.stackView addArrangedSubview:self.comment];
    [self.stackView addArrangedSubview:self.like];
    [self.stackView addArrangedSubview:self.star];
    
    
}

-(void)clickStar:(UIButton *)sender {
    sender.selected = !sender.selected;
    self.info.isFavorited = sender.selected;
    [[DBTool sharedManager] insertInfo:self.info];
}

-(void)clicklike:(UIButton *)sender {
    sender.selected = !sender.selected;
    self.info.isLiked = sender.selected;
    [[DBTool sharedManager] insertInfo:self.info];
    
}
@end
