//
//  FavouriteViewController.m
//  JC知乎日报
//
//  Created by wjc on 2024/11/17.
//
#import "StarViewController.h"

#import "FavouriteViewController.h"
#import "DBTool.h"
#import "extraInfo.h"
#import "Masonry.h"
#import "SDWebImage.h"
#import "NetworkManager.h"

@interface FavouriteViewController ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic,copy) NSArray *data;
@property (nonatomic,strong) UITableView *tableView;
@end

@implementation FavouriteViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupView];
    
}

- (void)viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setHidden:NO];
    [super viewWillAppear:animated];
}

-(void)setupView {
    self.view.backgroundColor = [UIColor whiteColor];
    self.title = @"我的收藏";
    
    self.tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width * 5 / 6, self.view.bounds.size.height) style:UITableViewStylePlain];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    
    UILabel *footerLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width * 5 / 6, 50)];
    footerLabel.text = @"已经没有更多内容";
    footerLabel.textAlignment = NSTextAlignmentCenter;
    footerLabel.textColor = [UIColor lightGrayColor];
    
    self.tableView.tableFooterView = footerLabel;
    
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"StarCell"];
    [self.view addSubview:self.tableView];

    self.data = [[DBTool sharedManager] fetchStarInfo];
    [self.tableView reloadData];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.data.count;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 100;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"StarCell" forIndexPath:indexPath];
    extraInfo *currentInfo = self.data[indexPath.row];
    UILabel *label = [[UILabel alloc] init];
    label.text = currentInfo.newsTopic;
    label.font = [UIFont boldSystemFontOfSize:18];
    label.numberOfLines = 2;
    label.textColor = [UIColor blackColor];
    [cell.contentView addSubview:label];
    
    
    UIImageView *imageView = [[UIImageView alloc] init];
    imageView.clipsToBounds = YES;
    imageView.layer.cornerRadius = 4;
    [imageView sd_setImageWithURL: [NSURL URLWithString:currentInfo.newsIamge]];
    [cell.contentView addSubview:imageView];
    
    
    [imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(cell.contentView);
        make.height.width.equalTo(@80);
        make.right.equalTo(cell.contentView).offset(-20);
    }];
    
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(cell.contentView);
        make.right.equalTo(imageView.mas_left).offset(-5);
        make.left.equalTo(cell.contentView).offset(20);
    }];
    
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    NSDictionary *info = @{@"index":@(indexPath.row),@"data":self.data};
    [[NSNotificationCenter defaultCenter] postNotificationName:@"StarInfo" object:nil userInfo:info];
    [self.navigationController dismissModalViewControllerAnimated:YES];
}

@end
