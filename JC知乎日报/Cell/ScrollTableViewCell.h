//
//  ScrollTableViewCell.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class TopStory;
@interface ScrollTableViewCell : UITableViewCell<UIScrollViewDelegate>
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIPageControl *pageControl;
@property (nonatomic, strong) NSTimer *timer;


- (void)configureWithTopStories:(NSArray<TopStory *> *)topStories;
@end

NS_ASSUME_NONNULL_END
