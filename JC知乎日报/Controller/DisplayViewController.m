//
//  DisplayViewController.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/28.
//

#import "DisplayViewController.h"
#import "DetailViewController.h"

#import "Story.h"
#import "DetailNews.h"
#import "NetworkManager.h"
#import "extraInfo.h"
#import "BottomView.h"

#import "Masonry.h"


@interface DisplayViewController ()<UIScrollViewDelegate>
@property (strong, nonatomic) UIScrollView *scrollView;
@property (strong, nonatomic) NSMutableDictionary<NSString *, extraInfo *> *extraInfoCache;
@property (strong, nonatomic) BottomView *bottomView;
@end

@implementation DisplayViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupView];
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

- (void)loadCurrentAndNeighboringStories {
    Story *curr = self.data[self.section][self.index];
    Story *pre = [[Story alloc] init];
    Story *next = [[Story alloc] init];
    
    
    
    [[NetworkManager sharedManager] fetchNewsDetail:curr.id completion:^(DetailNews * news, NSError *error) {
        if (error) {
            NSLog(@"displayVC get currNews : %@",error);
        }
    }];

}

-(void)popVC {
    [self.navigationController popToRootViewControllerAnimated:YES];
}


-(void)fetchData:(NSString *)ID {
    [[NetworkManager sharedManager]fetchNewsDetail:ID completion:^(DetailNews *news, NSError *error) {
            
    }];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    
}


@end
