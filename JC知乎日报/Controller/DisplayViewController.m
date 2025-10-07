#import "DisplayViewController.h"
#import "DetailViewController.h"
#import "CommentViewController.h"

#import "Story.h"
#import "DetailNews.h"
#import "NetworkManager.h"
#import "NewsDataManager.h"
#import "extraInfo.h"
#import "BottomView.h"

#import "Masonry.h"

#import "NSDate+Format.h"
#import "DBTool.h"

@interface DisplayViewController () <UIScrollViewDelegate>

@property (strong, nonatomic) UIScrollView *scrollView;
@property (strong, nonatomic) NSMutableDictionary<NSIndexPath *, DetailViewController *> *loadedDetailViews;
@property (strong, nonatomic) NSMutableDictionary<NSString *, extraInfo *> *extraInfoCache;
@property (strong, nonatomic) BottomView *bottomView;
@property (assign, nonatomic) NSInteger currentPage;
@property (assign, nonatomic) NSInteger total;
@end

@implementation DisplayViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupView];
    self.extraInfoCache = [NSMutableDictionary dictionary];
    self.loadedDetailViews = [NSMutableDictionary dictionary];
    [self loadCurrentPage];
    
    
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController.navigationBar setHidden:YES];
}

- (void)countTotal {
    self.total = 0;
    for (NSArray *sectionArray in [NewsDataManager sharedManager].allNews) {
        self.total += sectionArray.count;
    }
    
    self.currentPage = 0;
    for(int i = 0; i < self.section; i++) {
        self.currentPage += [[NewsDataManager sharedManager].allNews[i] count];
    }
    self.currentPage += self.index;
    [self loadStoryAtIndex:self.currentPage];
    self.scrollView.contentSize = CGSizeMake(self.view.frame.size.width * (self.total + 1),0);
    [self.scrollView setContentOffset:CGPointMake(self.view.frame.size.width * self.currentPage, 0)];
}

- (void)setupView {
    self.view.backgroundColor = [UIColor whiteColor];
    
    self.scrollView = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 60, self.view.bounds.size.width, self.view.bounds.size.height - 40)];
    self.scrollView.pagingEnabled = YES;
    self.scrollView.delegate = self;
    self.scrollView.showsHorizontalScrollIndicator = NO;

    self.scrollView.userInteractionEnabled = YES;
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
    NSInteger currentIndex = self.currentPage;
    NSInteger sectionIndex = 0;

    for (NSArray *sectionArray in [NewsDataManager sharedManager].allNews) {
        if (currentIndex < sectionArray.count) {
            break;
        } else {
            currentIndex -= sectionArray.count;
            sectionIndex++;
        }
    }
    Story *currentStory = [NewsDataManager sharedManager].allNews[sectionIndex][currentIndex];
    
    extraInfo* info = self.extraInfoCache[currentStory.id];
    
    CommentViewController *vc = [[CommentViewController alloc] init];
    vc.info = info;
    vc.storyID = currentStory.id;
    vc.title = [NSString stringWithFormat:@"%ld条评论",info.comments];

    [self.navigationController pushViewController:vc animated:YES];
    [self.navigationController.navigationBar setHidden:NO];
}

- (void)loadStoryAtIndex:(NSInteger)index {
    NSInteger currentIndex = index;
    NSInteger sectionIndex = 0;
        
    for (NSArray *sectionArray in [NewsDataManager sharedManager].allNews) {
        if (currentIndex < sectionArray.count) {
            break;
        } else {
            currentIndex -= sectionArray.count;
            sectionIndex++;
        }
    }
        
    if (sectionIndex >= [NewsDataManager sharedManager].allNews.count) {
        [self requestMoreDataAndRetryWithIndex:index];
        return;
    }
    
    NSIndexPath *indexPath = [NSIndexPath indexPathForRow:currentIndex inSection:sectionIndex];
    Story *story = [NewsDataManager sharedManager].allNews[sectionIndex][currentIndex];
    if (!self.loadedDetailViews[indexPath]) {
        
        DetailViewController *detailVC = [[DetailViewController alloc] init];
        
        CGFloat xOffset = self.view.frame.size.width * index;
        detailVC.view.frame = CGRectMake(xOffset, 0, self.view.frame.size.width, self.scrollView.frame.size.height);
        
        [self addChildViewController:detailVC];
        [self.scrollView addSubview:detailVC.view];
        
        self.loadedDetailViews[indexPath] = detailVC;
        
        [[NetworkManager sharedManager] fetchNewsDetail:story.id completion:^(DetailNews *news, NSError *error) {
            if (!error && news) {
                detailVC.detailNews = news;
            }
        }];
    }
    
    if (index == self.currentPage) {
        extraInfo *cachedInfo = [[DBTool sharedManager] fetchInfoForNewsID:story.id];
        
        if (cachedInfo) {
            [self.bottomView.like setSelected:cachedInfo.isLiked];
            [self.bottomView.star setSelected:cachedInfo.isFavorited];
        } else {
            cachedInfo = self.extraInfoCache[story.id];
            if (!cachedInfo) {
                cachedInfo = [[extraInfo alloc] init];
                cachedInfo.newsID = story.id;
                cachedInfo.newsTopic = story.title;
                cachedInfo.newsIamge = [story.images firstObject];
                cachedInfo.isLiked = NO;
                cachedInfo.isFavorited = NO;
            }
        }
    
        [[NetworkManager sharedManager] fetchNewsExtraInfo:story.id completion:^(extraInfo *info, NSError *error) {
            if (!error && info) {
                cachedInfo.comments = info.comments;
                cachedInfo.popularity = info.popularity;
                [self.bottomView setInfo:cachedInfo];
                [self.bottomView.like setSelected:cachedInfo.isLiked];
                [self.bottomView.star setSelected:cachedInfo.isFavorited];
                self.extraInfoCache[story.id] = cachedInfo;
                [[DBTool sharedManager] insertInfo:cachedInfo];
            } else {
                NSLog(@"Error fetching extra info: %@", error);
            }
        }];
    }
}

- (void)requestMoreDataAndRetryWithIndex:(NSInteger)index {
    NSString *date = [[NewsDataManager sharedManager] fetchDate];
    [[NetworkManager sharedManager] fetchDataNews:date completion:^(NSArray<Story *> *news, NSError *error) {
        if (!error && news.count > 0) {
            [[NewsDataManager sharedManager] addNews:news];
            [self loadStoryAtIndex:index];
        } else {
            NSLog(@"Error fetching more stories: %@", error);
        }
    }];
}



- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    CGFloat pageWidth = scrollView.frame.size.width;
    NSInteger newPage = (scrollView.contentOffset.x + pageWidth * 0.5) / pageWidth;
    
    
    
    if (newPage != self.currentPage) {
        self.currentPage = newPage;
        [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(loadCurrentPage) object:nil];
        [self performSelector:@selector(loadCurrentPage) withObject:nil];
    }
    
    
    if (scrollView.contentOffset.x + pageWidth * 3 >= scrollView.contentSize.width - pageWidth) {
        self.total += 5;
        self.scrollView.contentSize = CGSizeMake(self.view.frame.size.width * (self.total), 0);
    }
}

- (void)popVC {

    [self.navigationController popToRootViewControllerAnimated:YES];
}

- (void)loadCurrentPage {
    [self loadStoryAtIndex:self.currentPage];
    
    if (self.currentPage > 0) {
            [self loadStoryAtIndex:self.currentPage - 1];
    }

    [self loadStoryAtIndex:self.currentPage + 1];
    [self loadStoryAtIndex:self.currentPage + 2];

}

#pragma mark - Index Conversion Helpers
- (NSIndexPath *)indexPathForFlatIndex:(NSInteger)flatIndex {
    NSInteger section = 0;
    NSInteger row = flatIndex;
    for (NSArray *sectionArray in [NewsDataManager sharedManager].allNews) {
        if (row < sectionArray.count) {
            return [NSIndexPath indexPathForRow:row inSection:section + 1];
        } else {
            row -= sectionArray.count;
            section++;
        }
    }
    return nil;
}

- (NSInteger)flatIndexForIndexPath:(NSIndexPath *)indexPath {
    NSInteger flatIndex = 0;
    for (NSInteger i = 0; i < indexPath.section; i++) {
        flatIndex += [NewsDataManager sharedManager].allNews[i].count;
    }
    flatIndex += indexPath.row;
    return flatIndex;
}


@end
