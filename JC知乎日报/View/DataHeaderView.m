//
//  headerView.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/25.
//

#import "DataHeaderView.h"
#import "Masonry.h"
@implementation DataHeaderView


- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setUpView];
    }
    return self;
}

- (void)setSection:(NSInteger)section {
    _section = section;
    NSDate *currentDate = [NSDate date];
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDateComponents *components = [[NSDateComponents alloc] init];
    [components setDay:self.section * (-1)];
    NSDate *newDate = [calendar dateByAddingComponents:components toDate:currentDate options:0];
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"MM月dd日"];
    
    self.label.text = [dateFormatter stringFromDate:newDate];
}

- (void)setUpView {
    self.backgroundColor = [UIColor whiteColor];
    
    self.label = [[UILabel alloc] init];
    self.label.numberOfLines = 1;
    self.label.textColor = [UIColor grayColor];
    self.label.font = [UIFont boldSystemFontOfSize:14];
    [self addSubview:self.label];
    
    self.view = [[UIView alloc] init];
    self.view.backgroundColor = [UIColor lightGrayColor];
    [self addSubview:self.view];
    
    [self.label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self).offset(10);
        make.left.equalTo(self.mas_left).offset(10);
    }];
    [self.view mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self).offset(10);
        make.height.equalTo(@1);
        make.left.equalTo(self.label.mas_right).offset(8);
        make.right.equalTo(self);
    }];
}
@end
