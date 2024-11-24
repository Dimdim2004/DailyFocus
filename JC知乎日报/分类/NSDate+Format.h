//
//  NSDate+Format.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/30.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSDate (Format)
+ (NSString *)formattedDateStringWithDaysandMonths:(NSInteger)daysBefore;
+ (NSString *)formattedDateStringWithyyyyMMdd:(NSInteger)daysBefore;
+ (NSString *)formattedDateStringFromInterval:(NSTimeInterval)timestamp;
+ (NSString *)formattedDateStringWithyyyyMMdd:(NSInteger)daysBefore andDate:(NSString *)date;
@end

NS_ASSUME_NONNULL_END
