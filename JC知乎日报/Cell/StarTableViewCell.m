//
//  StarTableViewCell.m
//  JC知乎日报
//
//  Created by wjc on 2024/11/17.
//

#import "StarTableViewCell.h"
#import "Masonry.h"
@implementation StarTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = [UIFont boldSystemFontOfSize:30];
        _titleLabel.textColor = [UIColor blackColor];
        [self.contentView addSubview:_titleLabel];
        
        _thumbnailImageView = [[UIImageView alloc] init];
        [self.contentView addSubview:_thumbnailImageView];
        
        [_titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.contentView);
            make.width.equalTo(@200);
            make.left.equalTo(self.contentView).offset(20);
        }];
        [_thumbnailImageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.contentView);
            make.width.height.equalTo(@60);
            make.right.equalTo(self.contentView).offset(-20);
        }];
    }
    return self;
}


@end
