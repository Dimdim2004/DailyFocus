//
//  StarViewController.m
//  JC知乎日报
//
//  Created by wjc on 2024/11/17.
//

#import "StarViewController.h"
#import "CommentViewController.h"

#import "DetailViewController.h"
#import "Masonry.h"

#import "DetailNews.h"
#import "extraInfo.h"
#import "NetworkManager.h"
#import "Story.h"
#import "BottomView.h"
#import "DBTool.h"
@interface StarViewController ()<UIScrollViewDelegate>
@property(strong, nonatomic) UIScrollView *scrollView;
@property (strong, nonatomic) BottomView *bottomView;
@property (strong, nonatomic) NSMutableDictionary <NSString *, DetailNews*> *DetailNewCache;
@end

@implementation StarViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupView];
    self.DetailNewCache = [NSMutableDictionary dictionary];
    [self.scrollView setContentOffset:CGPointMake(self.view.frame.size.width * self.index, 0) animated:NO];
    [self scrollViewDidScroll:self.scrollView];
}

- (void)viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setHidden:YES];
    [super viewWillAppear:animated];

}

-(void)setupView {
    self.view.backgroundColor = [UIColor whiteColor];
    
    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 60, [UIScreen mainScreen].bounds.size.width, [UIScreen mainScreen].bounds.size.height - 40)];
    self.scrollView.pagingEnabled = YES;
    self.scrollView.delegate = self;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.contentSize = CGSizeMake(self.scrollView.frame.size.width * self.data.count, 0);
    [self.view addSubview:self.scrollView];
    
    self.bottomView = [[BottomView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.bottomView];
    [self.bottomView.back addTarget:self action:@selector(popVC) forControlEvents:UIControlEventTouchUpInside];
    [self.bottomView.comment addTarget:self action:@selector(pushVC) forControlEvents:UIControlEventTouchUpInside];
   [self.bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
       make.left.right.equalTo(self.view);
       make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom).offset(30);
       make.height.equalTo(@60);
   }];
}

-(void)pushVC {
    NSInteger currentIndex = [self getCurrentStoryIndex];
    extraInfo *currentInfo = self.data[currentIndex];
    
    
    CommentViewController *vc = [[CommentViewController alloc] init];
    vc.info = currentInfo;
    vc.storyID = currentInfo.newsID;
    vc.title = [NSString stringWithFormat:@"%ld条评论",currentInfo.comments];

    [self.navigationController pushViewController:vc animated:YES];
    [self.navigationController.navigationBar setHidden:NO];
}

-(void)popVC {
    [self.navigationController popViewControllerAnimated:YES];
    [[NSNotificationCenter defaultCenter] postNotificationName:@"BackToStarInfo" object:nil userInfo:nil];
}

- (NSInteger)getCurrentStoryIndex {

    return (NSInteger)(self.scrollView.contentOffset.x / self.scrollView.bounds.size.width);
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    NSInteger currentIndex = [self getCurrentStoryIndex];
    extraInfo *currentInfo = self.data[currentIndex];
    
    [[NetworkManager sharedManager] fetchNewsExtraInfo:currentInfo.newsID completion:^(extraInfo *info, NSError *error) {
        if (!error && info) {
            currentInfo.comments = info.comments;
            currentInfo.popularity = info.popularity;
            [self.bottomView setInfo:currentInfo];
            [self.bottomView.like setSelected:currentInfo.isLiked];
            [self.bottomView.star setSelected:currentInfo.isFavorited];
        }
    }];
    
    DetailNews *detail = self.DetailNewCache[currentInfo.newsID];
    
    if (detail == nil) {
        DetailViewController *detailVC = [[DetailViewController alloc] init];
        
        detailVC.view.frame = CGRectMake(self.scrollView.frame.size.width * currentIndex, 0, self.scrollView.frame.size.width, self.scrollView.frame.size.height);
        [self addChildViewController:detailVC];
        [self.scrollView addSubview:detailVC.view];
        [[NetworkManager sharedManager] fetchNewsDetail:currentInfo.newsID completion:^(DetailNews *news, NSError *error) {
            if (error) {
                NSLog(@"detailNews load error : %@", error);
            } else {
                detailVC.detailNews = news;
                self.DetailNewCache[currentInfo.newsID] = news;
            }
        }];
    }
    
    
}
@end
