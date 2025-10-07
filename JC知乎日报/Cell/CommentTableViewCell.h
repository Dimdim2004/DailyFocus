//
//  CommentTableViewCell.h
//  JC知乎日报
//
//  Created by wjc on 2024/11/4.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class ShortComment;
@interface CommentTableViewCell : UITableViewCell<UITextViewDelegate>
@property (strong, nonatomic) ShortComment *comment;
@property (strong, nonatomic) UILabel *usernameLabel;
@property (strong, nonatomic) UITextView *commentText;
@property (strong, nonatomic) UILabel *dateLabel;
@property (strong, nonatomic) UIImageView *avatar;
@property (strong, nonatomic) UIButton *likeButton;
@property (strong, nonatomic) UITextView *replyTextView;
@property (nonatomic, assign) BOOL isExpanded;
@property (nonatomic, assign) BOOL isLike;

+ (CGFloat)heightForComment:(ShortComment *)comment;
@end

NS_ASSUME_NONNULL_END
