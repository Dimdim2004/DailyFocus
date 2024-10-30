//
//  MainViewController.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import "NSDate+Format.h"

#import "MainViewController.h"
#import "DetailViewController.h"
#import "DisplayViewController.h"
#import "TopStoryViewController.h"

#import "Masonry.h"
#import "NetworkManager.h"
#import "AFNetworking.h"

#import "News.h"
#import "TopStory.h"
#import "Story.h"
#import "TopDisplayView.h"

#import "DataHeaderView.h"
#import "NavBarView.h"
#import "DetailNews.h"

#import "NewsTableViewCell.h"
#import "ScrollTableViewCell.h"

@interface MainViewController ()<UITableViewDelegate, UITableViewDataSource,UIScrollViewDelegate>
@property (nonatomic,strong) UIScrollView *scrollView;
@property (nonatomic,strong) UITableView *tableView;
@property (nonatomic,strong) NSMutableArray *data;
@property (nonatomic,strong) NSMutableArray *rataData;
@property (nonatomic,strong) News *news;
@property (nonatomic,assign) BOOL isLoad;
@property (nonatomic, strong) NSString *currentDate;
@property (nonatomic,strong) NavBarView *barView;
@property (nonatomic, strong) UIActivityIndicatorView *loadingIndicator;
@property (nonatomic, strong) dispatch_semaphore_t loadSemaphore;

@property (nonatomic, strong) TopStoryViewController *topVC;

@end

@implementation MainViewController

#pragma mark -  网络请求

- (void)viewDidLoad {
    [super viewDidLoad];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(pushVc:) name:@"detailInfo" object:nil];
    [self setUpView];
    [self setUpTabBar];
    [self fetchData];
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyyMMdd"];
    self.currentDate = [dateFormatter stringFromDate:[NSDate date]];
    self.loadSemaphore = dispatch_semaphore_create(1);
}

- (void)viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setHidden:NO];
    [super viewWillAppear:animated];
}

-(void)pushVc:(NSNotification *)notification {
    NSString *ID = notification.userInfo[@"newsID"];
    NSLog(@"%@",ID);
    [self LoadTopNews:self.data andID:ID];
}


-(void)setUpView {
    self.tableView = [[UITableView alloc] initWithFrame:[UIScreen mainScreen].bounds style:UITableViewStyleGrouped];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;

    self.tableView.sectionFooterHeight = 0;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    [self.tableView registerClass:[ScrollTableViewCell class] forCellReuseIdentifier:@"ScrollCell"];
    [self.view addSubview:self.tableView];
    [self.tableView registerClass:[NewsTableViewCell class] forCellReuseIdentifier:@"NewsCell"];
    [self.view addSubview:self.tableView];
}

-(void)setUpTabBar {
    self.barView = [[NavBarView alloc] initWithFrame:self.navigationController.navigationBar.bounds];
    [self.navigationController.navigationBar addSubview:self.barView];
    
    self.loadingIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
       self.loadingIndicator.hidesWhenStopped = YES;
    [self.view addSubview:self.loadingIndicator];
    [self.loadingIndicator mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.equalTo(@30);
        make.width.equalTo(@30);
        make.centerX.equalTo(self.view);
        make.centerY.equalTo(self.view).offset(400);
    }];

}
#pragma mark - 网络请求

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    
    CGFloat offsetY = scrollView.contentOffset.y;
    CGFloat contentHeight = scrollView.contentSize.height;
    CGFloat frameHeight = scrollView.frame.size.height;
        
        if (offsetY > contentHeight - frameHeight - 100) {
            [self LoadNetworkData];
        }

}

-(void)LoadNetworkData {
    if (self.isLoad) return;
    self.isLoad = YES;
    [self.loadingIndicator startAnimating];
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyyMMdd"];
    NSDate *current = [dateFormatter dateFromString:self.currentDate];
    NSDate *previousDate = [current dateByAddingTimeInterval:-86400];
    self.currentDate = [dateFormatter stringFromDate:previousDate];
    [[NetworkManager sharedManager] fetchDataNews:self.currentDate completion:^(NSArray<Story *> * _Nonnull news, NSError * _Nonnull error) {
            if (error) {
                NSLog(@"无法加载更多数据: %@", error);
                self.isLoad = NO;
            } else {
                [self.rataData addObject:news];
                [self.tableView reloadData];
                [self.loadingIndicator stopAnimating];
                self.isLoad = NO;
            }
    }];
}

-(void)fetchData {
    [[NetworkManager sharedManager] fetchLatestNewsWithCompletion:^(News * _Nonnull response, NSError * _Nonnull error) {
        if (error) {
            NSLog(@"Error fetching latest news: %@", error);
        } else {
            self.data = [NSMutableArray array];
            self.data = [NSMutableArray arrayWithArray:response.top_stories];
            self.rataData = [NSMutableArray array];
            [self.rataData addObject:response.stories];
            [self.tableView reloadData];
        }
    }];
}

-(void)LoadTopNews:(NSArray *)topStory andID:(NSString *)ID {
    if (dispatch_semaphore_wait(self.loadSemaphore, DISPATCH_TIME_NOW) != 0) {
            return;
        }
        [self.navigationController.navigationBar setHidden:YES];
    if(self.topVC == nil) {
        self.topVC = [[TopStoryViewController alloc] init];
    }
        
    self.topVC.data = [NSMutableArray arrayWithArray:topStory];
    self.topVC.ID = ID;
    [self.navigationController pushViewController:self.topVC animated:YES];
    
    dispatch_semaphore_signal(self.loadSemaphore);
}

-(void)LoadDetailNews:(NSString *)ID andSection:(NSInteger)section andRow:(NSInteger)row{
    if (dispatch_semaphore_wait(self.loadSemaphore, DISPATCH_TIME_NOW) != 0){
        return;
    }
    
    [[NetworkManager sharedManager] fetchNewsDetail:ID completion:^(DetailNews * _Nonnull news, NSError * _Nonnull error) {
        if(error) {
            NSLog(@"detailNews error");
        } else {
            DisplayViewController *vc = [[DisplayViewController alloc] init];
            vc.data = self.data;
            vc.section = section;
            vc.index = row;
            vc.date = [NSDate formattedDateStringWithyyyyMMdd:section];
            
            [self.navigationController pushViewController:vc animated:YES];
            dispatch_semaphore_signal(self.loadSemaphore);
        }
    }];
}
#pragma mark - tableView内容
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if(indexPath.section == 0) {
        ScrollTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ScrollCell" forIndexPath:indexPath];
        [cell configureWithTopStories:self.data];
        return cell;
    } else {
        NewsTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"NewsCell" forIndexPath:indexPath];
        NSArray *stories = self.rataData[indexPath.section - 1];

        [cell configureWithStory:stories[indexPath.row]];

        return cell;
    }
    return nil;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.rataData.count + 1;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    Story *story = self.rataData[indexPath.section - 1][indexPath.row];
    
    
    if(indexPath.section != 0) {
        [self LoadDetailNews:story.id andSection:indexPath.section - 1 andRow:indexPath.row];
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) {
        return 1;
    } else {
        return [self.rataData[section - 1] count];
    }
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    if (section > 1 ) {
        DataHeaderView *header = [[DataHeaderView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 30)];
        header.section = section - 1;

        return header;
    }
    return nil;

}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    if (section > 1 ) {
        return 30;
    }
    return 0;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0.001;
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    return nil;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if(indexPath.section == 0) {
        return 400;
    } else {
        return 100;
    }
   
        
}


@end
