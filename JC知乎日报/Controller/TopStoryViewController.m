//
//  TopStoryViewController.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/29.
//

#import "TopStoryViewController.h"
#import "DetailViewController.h"

#import "Masonry.h"

#import "extraInfo.h"
#import "NetworkManager.h"
#import "TopStory.h"
#import "BottomView.h"
@interface TopStoryViewController ()<UIScrollViewDelegate>
@property(strong, nonatomic) UIScrollView *scrollView;
@property (strong, nonatomic) BottomView *bottomView;
@property (strong, nonatomic) NSMutableDictionary<NSString *, extraInfo *> *extraInfoCache;

@end

@implementation TopStoryViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupView];
    [self setupDetailViews];
    
    self.extraInfoCache = [NSMutableDictionary dictionary];
}


-(void)setupView {
    self.view.backgroundColor = [UIColor whiteColor];
    
    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView.frame = [UIScreen mainScreen].bounds;
    self.scrollView.pagingEnabled = YES;
    self.scrollView.delegate = self;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.contentSize = CGSizeMake(self.view.frame.size.width * self.data.count, 0);
    [self.view addSubview:self.scrollView];
    
    self.bottomView = [[BottomView alloc] initWithFrame:CGRectZero];
    [self.view addSubview:self.bottomView];
    [self.bottomView.back addTarget:self action:@selector(popVC) forControlEvents:UIControlEventTouchUpInside];
    
   [self.bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
       make.left.right.equalTo(self.view);
       make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom).offset(30);
       make.height.equalTo(@60);
   }];
    
    
}

-(void)popVC {
    [self.navigationController popToRootViewControllerAnimated:YES];
}


- (void)setupDetailViews {
    for (NSInteger i = 0; i < self.data.count; i++) {
        TopStory *story = self.data[i];
        
        // 创建 DetailViewController 实例
        DetailViewController *detailVC = [[DetailViewController alloc] init];
        
        // 设置子控制器的 frame
        detailVC.view.frame = CGRectMake(self.view.frame.size.width * i, 0, self.view.frame.size.width, self.scrollView.frame.size.height);
        
        // 添加子控制器到当前视图控制器
        [self addChildViewController:detailVC];
        [self.scrollView addSubview:detailVC.view];
        
        // 定位到点击的 ID
        if ([story.id isEqualToString:self.ID]) {
            [self.scrollView setContentOffset:CGPointMake(self.view.frame.size.width * i, 0) animated:NO];
        }

        // 异步加载 DetailNews 数据
        [[NetworkManager sharedManager] fetchNewsDetail:story.id completion:^(DetailNews *news, NSError *error) {
            if (error) {
                NSLog(@"detailNews load error : %@", error);
            } else {
                detailVC.detailNews = news;
            }
        }];
    }
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    NSInteger currentIndex = [self getCurrentStoryIndex];
    NSString *currentStoryID = self.data[currentIndex].id;
    
    extraInfo *cachedInfo = self.extraInfoCache[currentStoryID];
    if (cachedInfo) {
        [self.bottomView setInfo:cachedInfo];
        [self.bottomView.like setSelected:cachedInfo.isLiked];
        [self.bottomView.star setSelected:cachedInfo.isFavorited];
    } else {
        [[NetworkManager sharedManager] fetchNewsExtraInfo:currentStoryID completion:^(extraInfo *info, NSError *error) {
            if (!error && info) {
                self.extraInfoCache[currentStoryID] = info;
                
                [self.bottomView setInfo:info];
                [self.bottomView.like setSelected:info.isLiked];
                [self.bottomView.star setSelected:info.isFavorited];
            } else {
                NSLog(@"Error fetching extra info: %@", error);
            }
        }];
    }
}


- (NSInteger)getCurrentStoryIndex {

    return (NSInteger)(self.scrollView.contentOffset.x / self.scrollView.bounds.size.width);
}
/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
