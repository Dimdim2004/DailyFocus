//
//  SpecificView.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/23.
//

#import <UIKit/UIKit.h>
#import "WebKit/WebKit.h"
NS_ASSUME_NONNULL_BEGIN

@interface SpecificView : UITableViewHeaderFooterView
@property (nonatomic, strong)WKWebView *webView;
@property (strong, nonatomic)UIImageView *imageViews;
@property (strong, nonatomic)UILabel *title;
@property (strong, nonatomic)UILabel *subtitle;
@end

NS_ASSUME_NONNULL_END
