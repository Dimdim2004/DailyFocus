//
//  NSDate+Format.m
//  JC知乎日报
//
//  Created by wjc on 2024/10/30.
//

#import "NSDate+Format.h"

@implementation NSDate (Format)
+ (NSString *)formattedDateStringWithDaysandMonths:(NSInteger)daysBefore {
    NSDate *currentDate = [NSDate date];
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDateComponents *components = [[NSDateComponents alloc] init];
    [components setDay:daysBefore * (-1)];
    NSDate *newDate = [calendar dateByAddingComponents:components toDate:currentDate options:0];
    
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"MM月dd日"];
    NSString *formattedDate = [dateFormatter stringFromDate:newDate];
    
    return formattedDate;
}
+ (NSString *)formattedDateStringWithyyyyMMdd:(NSInteger)daysBefore {
    NSDate *currentDate = [NSDate date];
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDateComponents *components = [[NSDateComponents alloc] init];
    [components setDay:daysBefore * (-1)];
    NSDate *newDate = [calendar dateByAddingComponents:components toDate:currentDate options:0];
    
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyyMMdd"];
    NSString *formattedDate = [dateFormatter stringFromDate:newDate];
    
    return formattedDate;
}

+ (NSString *)formattedDateStringWithyyyyMMdd:(NSInteger)daysBefore andDate:(NSString *)date {
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"yyyyMMdd"];
    NSDate *originalDate = [formatter dateFromString:date];
    NSCalendar *calendar = [NSCalendar currentCalendar];
    NSDateComponents *components = [[NSDateComponents alloc] init];
    [components setDay:daysBefore * (-1)];
    NSDate *newDate = [calendar dateByAddingComponents:components toDate:originalDate options:0];
    NSString *formattedDate = [formatter stringFromDate:newDate];
    
    return formattedDate;
}

+ (NSString *)formattedDateStringFromInterval:(NSTimeInterval)timestamp {
    NSDate *date = [NSDate dateWithTimeIntervalSince1970:timestamp];
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"MM-dd HH:mm:ss"];
    NSString *dateString = [dateFormatter stringFromDate:date];
    return dateString;
}

@end
