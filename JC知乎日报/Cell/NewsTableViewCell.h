//
//  NewsTableViewCell.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class Story;
@interface NewsTableViewCell : UITableViewCell
@property (strong, nonatomic)UIImageView *imageViews;
@property (strong, nonatomic)UILabel *title;
@property (strong, nonatomic)UILabel *subtitle;

- (void)configureWithStory:(Story *)story;
@end

NS_ASSUME_NONNULL_END
