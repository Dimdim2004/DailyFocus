//
//  DetailViewController.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/24.
//

#import <UIKit/UIKit.h>
#import "WebKit/WebKit.h"
NS_ASSUME_NONNULL_BEGIN
@class DetailNews;
@interface DetailViewController : UIViewController

@property (nonatomic, strong)WKWebView *webView;
@property (nonatomic, strong)DetailNews *detailNews;
@end

NS_ASSUME_NONNULL_END
