//
//  DetailViewController.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/24.
//

#import "DetailViewController.h"
#import "Masonry.h"

#import "DetailNews.h"
#import "extraInfo.h"
#import "NetworkManager.h"
#import "BottomView.h"
@interface DetailViewController ()

@property (strong, nonatomic) BottomView *bottomView;


@end

@implementation DetailViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.webView = [[WKWebView alloc] init];
    self.webView.autoresizingMask = UIViewAutoresizingFlexibleHeight | UIViewAutoresizingFlexibleWidth;
    [self.view addSubview:self.webView];
    
    
    self.bottomView = [[BottomView alloc] init];
    [self.bottomView.back addTarget:self action:@selector(popVC) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.bottomView];
    [self.bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.view);
        make.left.equalTo(self.view);
        make.right.equalTo(self.view);
        make.height.equalTo(@80);
    }];
    
        
    [self.webView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view);
        make.right.equalTo(self.view);
        make.bottom.equalTo(self.view);
        make.top.equalTo(self.view).offset(90);
    }];

    NSURL *url = [NSURL URLWithString:self.detailNews.originURL];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    
    [self.webView loadRequest:request];
    
    [[NetworkManager sharedManager] fetchNewsExtraInfo:self.detailNews.newsID completion:^(extraInfo *info, NSError *error) {
           if (error) {
               NSLog(@"infoFetch error");
           } else {
               self.bottomView.info = info;
           }
       }];
}

-(void)popVC {
    [self.navigationController popToRootViewControllerAnimated:YES];
}

@end
