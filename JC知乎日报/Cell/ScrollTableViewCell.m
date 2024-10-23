//
//  ScrollTableViewCell.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import "ScrollTableViewCell.h"
#import "Masonry.h"
#import "TopDisplayView.h"
#import "TopStory.h"
#import "SDWebImage.h"
@implementation ScrollTableViewCell

-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
   self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
   if (self) {
       [self setupScrollView];
       [self setupPageControl];
       _timer = [NSTimer scheduledTimerWithTimeInterval:2.0 target:self selector:@selector(nextPage) userInfo:nil repeats:YES];
       NSRunLoop *loop = [NSRunLoop currentRunLoop];
       [loop addTimer:self.timer forMode:NSRunLoopCommonModes];
   }
   return self;
}


- (void)setupScrollView {
   
   // 设置滚动视图
   self.scrollView = [[UIScrollView alloc] init];
   self.scrollView.pagingEnabled = YES;
   self.scrollView.scrollEnabled = YES;
   self.scrollView.delegate = self;
   self.scrollView.showsHorizontalScrollIndicator = NO;
   self.scrollView.translatesAutoresizingMaskIntoConstraints = NO;
   [self.contentView addSubview:self.scrollView];
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
   
}
- (void)setupPageControl {
   self.pageControl = [[UIPageControl alloc] initWithFrame:CGRectZero];
   self.pageControl.translatesAutoresizingMaskIntoConstraints = NO;
   self.pageControl.pageIndicatorTintColor = [UIColor grayColor];
  
   self.pageControl.currentPage = 0;
   self.pageControl.userInteractionEnabled = NO;
   
   [self.contentView addSubview:self.pageControl];
   
    [self.pageControl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.scrollView).offset(-10);
        make.right.equalTo(self.scrollView).offset(-20);
        
    }];
}

- (void)configureWithTopStories:(NSArray<TopStory *> *)topStories {
    CGFloat width = self.scrollView.frame.size.width;
    CGFloat height = self.scrollView.frame.size.height;
    self.pageControl.numberOfPages = topStories.count;
    [self.scrollView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    

    for (int i = 0; i < topStories.count + 2; i++) {

        TopStory *story;
        CGFloat TopStoryWidth;
        if(i == 0) {
            story = topStories[topStories.count - 1];
        } else if (i == topStories.count + 1) {
            story = topStories[0];
        } else {
            story = topStories[i - 1];
            TopStoryWidth = i * width;
        }
        TopDisplayView *topDisplayView = [[TopDisplayView alloc] initWithFrame:CGRectMake(i * width, 0, width, height)];
        
        topDisplayView.title.text = story.title;
        topDisplayView.subtitle.text = story.hint;
        [topDisplayView.imageView sd_setImageWithURL:[NSURL URLWithString:story.image]
                                   placeholderImage:[UIImage imageNamed:@"placeholder"]];
        topDisplayView.newsID = story.id;
        [self.scrollView addSubview:topDisplayView];
    }
    
    self.scrollView.contentSize = CGSizeMake(width * (topStories.count + 2), height);
    
    self.pageControl.numberOfPages = topStories.count;
    
    [self.scrollView setContentOffset:CGPointMake(self.scrollView.frame.size.width, 0) animated:NO];
}

#pragma mark - 实现无限滚动视图

- (void)setupTimer {
   self.timer = [NSTimer scheduledTimerWithTimeInterval:2.0 target:self selector:@selector(nextPage) userInfo:nil repeats:YES];
}

-(void)scrollViewWillBeginDragging:(UIScrollView *)scrollView{
   if ([_timer isValid]) {
       [_timer invalidate];
       _timer = nil;
   }
}
-(void)scrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate{
   if (![_timer isValid]) {
       _timer = [NSTimer scheduledTimerWithTimeInterval:2.0 target:self selector:@selector(nextPage) userInfo:nil repeats:YES];
       NSRunLoop *loop = [NSRunLoop currentRunLoop];
       [loop addTimer:self.timer forMode:NSRunLoopCommonModes];
   }
}

- (void)nextPage {
   NSInteger page = self.pageControl.currentPage;
   page++;
   CGFloat offsetX = (page + 1) * self.scrollView.frame.size.width; // 偏移量加1，因为第1页是假的
   [self.scrollView setContentOffset:CGPointMake(offsetX, 0) animated:YES];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
   CGFloat offsetX = scrollView.contentOffset.x;
   CGFloat pageWidth = scrollView.frame.size.width;
   
   if (offsetX >= pageWidth * 6) {
       // 滚动到假的最后一页，瞬间跳到实际第一页
       [self.scrollView setContentOffset:CGPointMake(pageWidth, 0) animated:NO];
   } else if (offsetX <= 0) {
       // 滚动到假的第一页，瞬间跳到实际最后一页
       [self.scrollView setContentOffset:CGPointMake(pageWidth * 5, 0) animated:NO];
   }
   
   // 更新UIPageControl的当前页
   NSInteger currentPage = (scrollView.contentOffset.x - pageWidth / 2) / pageWidth;
   self.pageControl.currentPage = currentPage;
    
    
}
@end
