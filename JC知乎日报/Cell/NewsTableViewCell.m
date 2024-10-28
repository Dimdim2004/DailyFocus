//
//  NewsTableViewCell.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import "NewsTableViewCell.h"
#import "Masonry.h"
#import "SDWebImage.h"
#import "Story.h"
@implementation NewsTableViewCell

-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
   self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
   if (self) {
       [self setupView];

   }
   return self;
}

-(void)setupView {
    // 初始化 UIImageView
    self.imageViews = [[UIImageView alloc] init];
    self.imageViews.contentMode = UIViewContentModeScaleAspectFill;
    self.imageViews.clipsToBounds = YES;
    [self addSubview:self.imageViews];
    
    // 初始化标题 UILabel
    self.title = [[UILabel alloc] init];
    self.title.font = [UIFont boldSystemFontOfSize:18];
    self.title.numberOfLines = 2;
    self.title.textColor = [UIColor blackColor];
    [self addSubview:self.title];
    
    // 初始化副标题 UILabel
    self.subtitle = [[UILabel alloc] init];
    self.subtitle.font = [UIFont systemFontOfSize:14];
    self.subtitle.textColor = [UIColor lightGrayColor];
    [self addSubview:self.subtitle];
    
    [self setupConstraints];
}

- (void)setupConstraints {
    [self.imageViews mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.equalTo(@70);
        make.height.equalTo(@70);
        make.centerY.equalTo(self.contentView);
        make.right.equalTo(self.contentView).offset(-10);
    }];
    
    [self.title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.mas_left).offset(16);
        make.top.equalTo(self.mas_top).offset(20);
        make.right.equalTo(self.imageViews.mas_left).offset(-10);
    }];
    
    [self.subtitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.mas_left).offset(16);
        make.top.equalTo(self.title.mas_bottom).offset(10);
        make.right.equalTo(self.imageViews.mas_left).offset(-10);
    }];
}

- (void)configureWithStory:(Story *)story{
    self.title.text = story.title;
    self.subtitle.text = story.hint;
    [self.imageViews sd_setImageWithURL:[NSURL URLWithString:[story.images firstObject]]
                               placeholderImage:[UIImage imageNamed:@"placeholder"]];
}
@end
