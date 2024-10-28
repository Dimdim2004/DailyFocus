//
//  DisplayViewController.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/28.
//

#import "DisplayViewController.h"
#import "DetailViewController.h"

@interface DisplayViewController ()
@property (strong, nonatomic) UIScrollView *scrollView;

@end

@implementation DisplayViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupView];
}

-(void)setupView {
    self.scrollView = [[UIScrollView alloc] initWithFrame:[UIScreen mainScreen].bounds];
    
    [self.view addSubview:self.scrollView];
    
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
