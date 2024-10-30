//
//  NavBarView.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/24.
//

#import "NavBarView.h"
#import "Masonry.h"
@implementation NavBarView


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setUpview];
    }
    return self;
}

-(void)setUpview {
    self.backgroundColor = [UIColor colorWithRed:246 / 256.0  green:246 / 256.0  blue:246 / 256.0  alpha:1];
    
    UILabel *title = [[UILabel alloc] init];
    title.text = @"知乎日报";
    title.font = [UIFont boldSystemFontOfSize:25];
    [self addSubview: title];
    
    UIView *line = [[UIView alloc] init];
    line.backgroundColor = [UIColor lightGrayColor];
    [self addSubview:line];
    
    UIImageView *imageView = [[UIImageView alloc] init];
    imageView.image = [UIImage systemImageNamed:@"person.circle"];
    imageView.clipsToBounds = YES;
    imageView.layer.cornerRadius = 10;
    [self addSubview:imageView];
    
    [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(10);
        make.centerY.equalTo(self).offset(-3);
        make.height.equalTo(@30);
        make.width.equalTo(@30);
    }];
    
    [line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(imageView.mas_right).offset(10);
        make.centerY.equalTo(self).offset(-3);        make.height.equalTo(@30);
        make.width.equalTo(@1);
    }];
    
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(line.mas_right).offset(12);
        make.centerY.equalTo(self).offset(-3);
    }];
}
@end
