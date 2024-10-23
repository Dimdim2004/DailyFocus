//
//  TopDisplayView.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/22.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface TopDisplayView : UIView
@property (strong, nonatomic)UIImageView *imageView;
@property (strong, nonatomic)UILabel *title;
@property (strong, nonatomic)UILabel *subtitle;
@property (strong, nonatomic)NSString *newsID;
@end

NS_ASSUME_NONNULL_END
