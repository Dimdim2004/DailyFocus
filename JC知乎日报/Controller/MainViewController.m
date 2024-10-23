//
//  MainViewController.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import "MainViewController.h"
#import "Masonry.h"
#import "NetworkManager.h"
#import "AFNetworking.h"
#import "News.h"
#import "TopStory.h"
#import "Story.h"
#import "NewsTableViewCell.h"
#import "ScrollTableViewCell.h"

@interface MainViewController ()<UITableViewDelegate, UITableViewDataSource,UIScrollViewDelegate>
@property (nonatomic,strong) UIScrollView *scrollView;
@property (nonatomic,strong) UITableView *tableView;
@property (nonatomic,strong) NSMutableArray *data;
@property (nonatomic, assign) CGFloat firstCellHeight;
@property (nonatomic,strong) News *news;
@end

@implementation MainViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setUpView];
    [self setUpTabBar];
    [self fetchData];
}

-(void)fetchData {
    [[NetworkManager sharedManager] fetchLatestNewsWithCompletion:^(News * _Nonnull response, NSError * _Nonnull error) {
        if (error) {
            NSLog(@"Error fetching latest news: %@", error);
        } else {
            self.data = [NSMutableArray array];
            self.data = [NSMutableArray arrayWithArray:response.top_stories];
            [self.tableView reloadData];
        }
    }];
}

-(void)setUpView {
    self.tableView = [[UITableView alloc] initWithFrame:[UIScreen mainScreen].bounds];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    [self.tableView registerClass:[ScrollTableViewCell class] forCellReuseIdentifier:@"ScrollCell"];
        [self.view addSubview:self.tableView];
    [self.tableView registerClass:[NewsTableViewCell class] forCellReuseIdentifier:@"NewsCell"];
        [self.view addSubview:self.tableView];
}

-(void)setUpTabBar {
    UILabel *title = [[UILabel alloc] init];
    title.text = @"知乎日报";
    title.font = [UIFont boldSystemFontOfSize:25];
    [self.navigationController.navigationBar addSubview: title];
    
    UIView *line = [[UIView alloc] init];
    line.backgroundColor = [UIColor lightGrayColor];
    [self.navigationController.navigationBar addSubview:line];
    
    UIImageView *imageView = [[UIImageView alloc] init];
    imageView.image = [UIImage systemImageNamed:@"person.circle"];
    imageView.clipsToBounds = YES;
    imageView.layer.cornerRadius = 10;
    [self.navigationController.navigationBar addSubview:imageView];
    
    [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.navigationController.navigationBar).offset(10);
        make.centerY.equalTo(self.navigationController.navigationBar).offset(-3);
        make.height.equalTo(@30);
        make.width.equalTo(@30);
    }];
    
    [line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(imageView.mas_right).offset(10);
        make.centerY.equalTo(self.navigationController.navigationBar).offset(-3);        make.height.equalTo(@30);
        make.width.equalTo(@1);
    }];
    
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(line.mas_right).offset(12);
        make.centerY.equalTo(self.navigationController.navigationBar).offset(-3);
    }];
    
   
    
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    switch (indexPath.section) {
        case 0:
            {
                ScrollTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"ScrollCell" forIndexPath:indexPath];
                [cell configureWithTopStories:self.data];
                return cell;
            }
            break;
        case 1:{
            NewsTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"NewsCell" forIndexPath:indexPath];
            return cell;
        }
            
            break;
        default:
            break;
    }
    return nil;
}
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    switch (section) {
        case 0:
            return 1;
        case 1:
            return self.news.stories.count;
        case 2:
            return 1;
        case 3:
            return 1;
        case 4:
            return 1;
        default:
            return 0;
    }
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
   switch (indexPath.section) {
       case 0:
           return self.firstCellHeight;
       case 1:
           return 80;
       case 2:
           return 150;
       case 3:
           return 150;
       case 4:
           return 180;
       default:
           return 0;
   }
}
- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    // 获取滚动的偏移量
    CGFloat offsetY = scrollView.contentOffset.y;
    NSLog(@"%f",offsetY);
    if (offsetY < 0) {
        // 获取 indexPath 为 (0, 0) 的第一个 cell
        NSIndexPath *firstIndexPath = [NSIndexPath indexPathForRow:0 inSection:0];
        ScrollTableViewCell *firstCell = [self.tableView cellForRowAtIndexPath:firstIndexPath];
        
        if (firstCell) {
            self.firstCellHeight = 300 - offsetY;
            [firstCell.scrollView mas_updateConstraints:^(MASConstraintMaker *make) {
                make.edges.equalTo(firstCell.contentView);
            }];
            [self.tableView reloadData];
            [self.tableView endUpdates];
            
        }
    }
}


@end
