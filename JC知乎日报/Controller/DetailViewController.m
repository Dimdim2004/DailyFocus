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



@end

@implementation DetailViewController

-(void)setDetailNews:(DetailNews *)detailNews {
    _detailNews = detailNews;
    NSURL *url = [NSURL URLWithString:self.detailNews.originURL];
    NSURLRequest *request = [NSURLRequest requestWithURL:url];
    
    [self.webView loadRequest:request];
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.webView = [[WKWebView alloc] init];
    self.webView.autoresizingMask = UIViewAutoresizingFlexibleHeight | UIViewAutoresizingFlexibleWidth;
    [self.view addSubview:self.webView];
    
    
        
    [self.webView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.view);
        make.right.equalTo(self.view);
        make.bottom.equalTo(self.view).offset(-120);
        make.top.equalTo(self.view);
    }];

    
}



@end
