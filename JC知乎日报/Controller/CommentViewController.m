//
//  CommentViewController.m
//  JC知乎日报
//
//  Created by wjc on 2024/11/4.
//

#import "CommentViewController.h"
#import "ShortComment.h"
#import "LongComment.h"
#import "CommentTableViewCell.h"
#import "LongCommentTableViewCell.h"
#import "extraInfo.h"
#import "ReplyTo.h"
#import "NetworkManager.h"
#import "ShortComment.h"
#import "LongCommentTableViewCell.h"




@interface CommentViewController () <UITableViewDataSource, UITableViewDelegate>
@property (strong, nonatomic) UITableView *tableView;
@property (strong, nonatomic) NSMutableArray<LongComment *> *longComments;
@property (strong, nonatomic) NSMutableArray<ShortComment *> *shortComments;
@property (nonatomic, strong) NSMutableDictionary<NSNumber *, NSNumber *> *heightCache;
@end


@implementation CommentViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self setupTableView];
    [self fetchAllCommentsForNewsID:self.storyID];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reloadCell1:) name:@"cellChange" object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:    self selector:@selector(reloadCell2:) name:@"LongcellChange" object:nil];
    self.heightCache = [NSMutableDictionary dictionary];
}

- (void)setupTableView {
    self.tableView = [[UITableView alloc] initWithFrame:self.view.bounds style:UITableViewStylePlain];
    self.tableView.dataSource = self;
    self.tableView.delegate = self;
    self.tableView.rowHeight = UITableViewAutomaticDimension;
    [self.view addSubview:self.tableView];
    [self.tableView registerClass:[CommentTableViewCell class] forCellReuseIdentifier:@"CommentCell"];
    [self.tableView registerClass:[LongCommentTableViewCell class] forCellReuseIdentifier:@"LongCommentCell"];
    
    UILabel *footerLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width * 5 / 6, 50)];
    footerLabel.text = @"已经没有更多评论";
    footerLabel.textAlignment = NSTextAlignmentCenter;
    footerLabel.textColor = [UIColor lightGrayColor];
    
    self.tableView.tableFooterView = footerLabel;
}

- (void)fetchAllCommentsForNewsID:(NSString *)newsID {
    dispatch_group_t group = dispatch_group_create();
    
    dispatch_group_enter(group);
    [[NetworkManager sharedManager] fetchLongCommentsForNewsID:newsID completion:^(NSMutableArray<LongComment *> *comments, NSError *error) {
        if (!error) {
            self.longComments = comments;
        }
        dispatch_group_leave(group);
    }];
    
    dispatch_group_enter(group);
    [[NetworkManager sharedManager] fetchShortCommentsForNewsID:newsID completion:^(NSMutableArray<ShortComment *> *comments, NSError *error) {
        if (!error) {
            self.shortComments = comments;
        }
        dispatch_group_leave(group);
    }];
    
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        [self.tableView reloadData];
    });
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    NSInteger sections = 0;
    if (self.longComments.count > 0) {
        sections++;
    }
    if (self.shortComments.count > 0) {
        sections++;
    }
    return sections;
}

    - (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
        if (section == 0 && self.longComments.count > 0) {
            return self.longComments.count;
        } else if ((section == 1 || (section == 0 && self.longComments.count == 0)) && self.shortComments.count > 0) {
            return self.shortComments.count;
        }
        return 0;
    }

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    NSString *title;
    if (section == 0 && self.longComments.count > 0) {
        title = [NSString stringWithFormat:@"%ld条长评",self.longComments.count];
    } else if ((section == 1 || (section == 0 && self.longComments.count == 0)) && self.shortComments.count > 0){
        title = [NSString stringWithFormat:@"%ld条短评评",self.shortComments.count];
    }
    return title;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSNumber *commentID = nil;

    // 确定评论的 ID
    if (indexPath.section == 0 && self.longComments.count > 0) {
        commentID = @(self.longComments[indexPath.row].commentId);
    } else if ((indexPath.section == 1 || (indexPath.section == 0 && self.longComments.count == 0)) && self.shortComments.count > 0) {
        commentID = @(self.shortComments[indexPath.row].commentId);
    }

    NSNumber *cachedHeight = self.heightCache[commentID];
    if (cachedHeight) {
        return cachedHeight.floatValue;
    }
    CGFloat height = 0.0;
    if (indexPath.section == 0 && self.longComments.count > 0) {
        LongComment* comment = self.longComments[indexPath.row];
        height = [LongCommentTableViewCell heightForComment:comment];
    } else if ((indexPath.section == 1 || (indexPath.section == 0 && self.longComments.count == 0)) && self.shortComments.count > 0) {
        ShortComment *comment = self.shortComments[indexPath.row];
        height = [CommentTableViewCell heightForComment:comment];
    }
    self.heightCache[commentID] = @(height); // 缓存高度
    return height;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0 && self.longComments.count > 0) {
        LongCommentTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"LongCommentCell" forIndexPath:indexPath];    cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.comment = self.longComments[indexPath.row];
        return cell;
    } else if ((indexPath.section == 1 || (indexPath.section == 0 && self.longComments.count == 0)) && self.shortComments.count > 0) {
        CommentTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"CommentCell" forIndexPath:indexPath];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.comment = self.shortComments[indexPath.row];
        return cell;
    }
    return nil;
}

-(void)reloadCell1:(NSNotification *)notification {
    CommentTableViewCell* cell = notification.userInfo[@"cell"];
    NSIndexPath *indexPath = [self.tableView indexPathForCell:cell];
    NSNumber *commentID = notification.userInfo[@"commentID"];
    ShortComment *commment =  self.shortComments[indexPath.row];
    commment.isExpanded = !commment.isExpanded;
    commment.isLike = [notification.userInfo[@"isLike"] boolValue];
    [self.tableView beginUpdates];
    if (commentID) {
           [self.heightCache removeObjectForKey:commentID];
       }
    [self.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
    [self.tableView endUpdates];
}

-(void)reloadCell2:(NSNotification *)notification {
    LongCommentTableViewCell* cell = notification.userInfo[@"cell"];
    NSNumber *commentID = notification.userInfo[@"commentID"];
    NSIndexPath *indexPath = [self.tableView indexPathForCell:cell];
    LongComment *commment = self.longComments[indexPath.row];
    commment.isLike = [notification.userInfo[@"isLike"] boolValue];
    commment.isExpanded = !commment.isExpanded;
    [self.tableView beginUpdates];
    if (commentID) {
           [self.heightCache removeObjectForKey:commentID];
       }
    [self.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
    [self.tableView endUpdates];
}
@end
