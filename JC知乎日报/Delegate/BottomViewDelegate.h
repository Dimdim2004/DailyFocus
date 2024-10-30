//
//  BottomViewDelegate.h
//  JC知乎日报
//
//  Created by wjc on 2024/10/30.
//
#import <Foundation/Foundation.h>
#ifndef BottomViewDelegate_h
#define BottomViewDelegate_h
@protocol BottomViewDelegate <NSObject>
- (void)bottomViewDidLike:(BOOL)isLiked;
- (void)bottomViewDidFavorite:(BOOL)isFavorited;
@end

#endif /* BottomViewDelegate_h */
