//
//  TopStoryViewController.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/29.
//

#import "TopStoryViewController.h"
#import "DetailViewController.h"
#import "CommentViewController.h"


#import "Masonry.h"

#import "extraInfo.h"
#import "NetworkManager.h"
#import "TopStory.h"
#import "BottomView.h"
#import "DBTool.h"

@interface TopStoryViewController ()<UIScrollViewDelegate>
@property(strong, nonatomic) UIScrollView *scrollView;
@property (strong, nonatomic) BottomView *bottomView;
@property (strong, nonatomic) NSMutableDictionary<NSString *, extraInfo *> *extraInfoCache;
@property (assign, nonatomic) NSInteger index;

@end

@implementation TopStoryViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupView];
    [self setupDetailViews];
    
    self.extraInfoCache = [NSMutableDictionary dictionary];
    [self scrollViewDidScroll:self.scrollView];
}

-(void)viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setHidden:YES];
    [super viewWillAppear:animated];
}

-(void)setoffSet {
    for (int i = 0; i < self.data.count; i++) {
        if ([self.data[i].id isEqualToString:self.ID]) {
            self.index = i;
            break;
        }
    }
    NSLog(@"%ld",self.index);
    [self.scrollView setContentOffset:CGPointMake(self.view.frame.size.width * self.index, 0)];
}

-(void)setupView {
    self.view.backgroundColor = [UIColor whiteColor];
    
    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 60, self.view.bounds.size.width, self.view.bounds.size.height - 40)];
    self.scrollView.pagingEnabled = YES;
    self.scrollView.delegate = self;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.contentSize = CGSizeMake(self.view.frame.size.width * self.data.count, 0);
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
    TopStory *currentStory = self.data[currentIndex];
    extraInfo *cachedInfo = self.extraInfoCache[currentStory.id];
    
    
    CommentViewController *vc = [[CommentViewController alloc] init];
    vc.info = cachedInfo;
    vc.storyID = currentStory.id;
    vc.title = [NSString stringWithFormat:@"%ld条评论",cachedInfo.comments];

    [self.navigationController pushViewController:vc animated:YES];
    [self.navigationController.navigationBar setHidden:NO];
}

-(void)popVC {
    [self.navigationController popToRootViewControllerAnimated:YES];
}


- (void)setupDetailViews {
    for (NSInteger i = 0; i < self.data.count; i++) {
        TopStory *story = self.data[i];
        
        DetailViewController *detailVC = [[DetailViewController alloc] init];
        
        detailVC.view.frame = CGRectMake(self.view.frame.size.width * i, 0, self.view.frame.size.width, self.scrollView.frame.size.height);
        [self addChildViewController:detailVC];
        [self.scrollView addSubview:detailVC.view];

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
    TopStory *topStory = self.data[currentIndex];
    NSString *currentStoryID = self.data[currentIndex].id;
    
    extraInfo *cachedInfo = [[DBTool sharedManager] fetchInfoForNewsID:currentStoryID];
    
    if (cachedInfo) {
        [self.bottomView.like setSelected:cachedInfo.isLiked];
        [self.bottomView.star setSelected:cachedInfo.isFavorited];
    } else {
        cachedInfo = self.extraInfoCache[currentStoryID];
        if (!cachedInfo) {
            cachedInfo = [[extraInfo alloc] init];
            cachedInfo.newsID = currentStoryID;
            cachedInfo.newsTopic = topStory.title;
            cachedInfo.newsIamge = topStory.image ;
            cachedInfo.isLiked = NO;
            cachedInfo.isFavorited = NO;
        }
    }
    
    [[NetworkManager sharedManager] fetchNewsExtraInfo:currentStoryID completion:^(extraInfo *info, NSError *error) {
        if (!error && info) {
            cachedInfo.comments = info.comments;
            cachedInfo.popularity = info.popularity;
            [self.bottomView setInfo:cachedInfo];
            [self.bottomView.like setSelected:cachedInfo.isLiked];
            [self.bottomView.star setSelected:cachedInfo.isFavorited];
            self.extraInfoCache[currentStoryID] = cachedInfo;
            [[DBTool sharedManager] insertInfo:cachedInfo];
        } else {
            NSLog(@"Error fetching extra info: %@", error);
        }
    }];
    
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
