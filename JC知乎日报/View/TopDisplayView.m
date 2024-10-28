//
//  TopDisplayView.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import "TopDisplayView.h"
#import "Masonry.h"
@implementation TopDisplayView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupViews];
        [self setupConstraints];
    }
    return self;
}

- (void)setupViews {

    self.imageView = [[UIImageView alloc] init];
    self.imageView.contentMode = UIViewContentModeScaleAspectFill;
    self.imageView.clipsToBounds = YES;
    [self addSubview:self.imageView];
    

    self.title = [[UILabel alloc] init];
    self.title.font = [UIFont boldSystemFontOfSize:22];
    self.title.numberOfLines = 0;
    self.title.textColor = [UIColor whiteColor];
    [self addSubview:self.title];
    

    self.subtitle = [[UILabel alloc] init];
    self.subtitle.font = [UIFont systemFontOfSize:14];
    self.subtitle.textColor = [UIColor whiteColor];
    [self addSubview:self.subtitle];
    
        UIBlurEffect *blurEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleLight];
        UIVisualEffectView *blurEffectView = [[UIVisualEffectView alloc] initWithEffect:blurEffect];
        blurEffectView.frame = self.bounds;
        blurEffectView.alpha = 1.0;
        CAGradientLayer *gradientLayer = [CAGradientLayer layer];
        gradientLayer.frame = blurEffectView.bounds;
        
        gradientLayer.colors = @[(id)[UIColor colorWithWhite:1.0 alpha:0.0].CGColor,
                                 (id)[UIColor colorWithWhite:1.0 alpha:0.8].CGColor,  // 半透明
                                 (id)[UIColor colorWithWhite:1.0 alpha:1.0].CGColor];
        gradientLayer.startPoint = CGPointMake(0.5, 0.5);
        gradientLayer.endPoint = CGPointMake(0.5, 1.0);
        blurEffectView.layer.mask = gradientLayer;
        
        // 4. 将模糊效果视图添加到图片视图上
        [self insertSubview:blurEffectView atIndex:1];
    
}

- (void)setupConstraints {
    [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    [self.title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.mas_left).offset(16);
        make.bottom.equalTo(self.mas_bottom).offset(-50);
        make.right.equalTo(self.mas_right).offset(-16);
    }];
    
    [self.subtitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.title);
        make.top.equalTo(self.title.mas_bottom).offset(14);
        make.right.equalTo(self.title);
    }];
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    NSDictionary *info = @{@"newsID":self.newsID};
    [[NSNotificationCenter defaultCenter] postNotificationName:@"detailInfo" object:nil userInfo:info];
}
@end
