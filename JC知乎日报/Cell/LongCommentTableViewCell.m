//
//  LongCommentTableViewCell.m
//  JC知乎日报
//
//  Created by wjc on 2024/11/5.
//

#import "LongCommentTableViewCell.h"
#import "Masonry.h"
#import "LongComment.h"
#import "SDWebImage.h"
#import "NSDate+Format.h"
#import "ReplyTo.h"

@implementation LongCommentTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupViews];
        [self setupConstraints];
    }
    return self;
}

- (void)setComment:(LongComment *)comment {
    _comment = comment;
    NSURL *url = [NSURL URLWithString:comment.avatar];
    [self.avatar sd_setImageWithURL:url];
    self.usernameLabel.text = comment.author;
    self.commentText.text = comment.content;
    [self.likeButton setTitle:[NSString stringWithFormat:@"%ld", comment.likes] forState:UIControlStateNormal];
    [self.likeButton setTitle:[NSString stringWithFormat:@"%ld", comment.likes + 1] forState:UIControlStateSelected];
    self.dateLabel.text = [NSDate formattedDateStringFromInterval:comment.time];
    self.isExpanded = comment.isExpanded;
    if (comment.replyTo) {
        NSString *replyText = [NSString stringWithFormat:@"// %@：%@", comment.replyTo.author, comment.replyTo.content];
        [self updateReplyTextViewWithText:replyText];
    } else {
        self.replyTextView.hidden = YES;
    }
    
}

- (void)updateReplyTextViewWithText:(NSString *)text {
    self.replyTextView.text = text;
    // 计算文本高度
    CGSize size = [self.replyTextView sizeThatFits:CGSizeMake(323, CGFLOAT_MAX)];
    CGFloat lineCount = floor(size.height / self.replyTextView.font.lineHeight);
    if (lineCount > 3 && !self.isExpanded) {
        // 截断文本并添加“...展开”
        NSString *truncatedText = [text substringToIndex:[self truncatedTextIndexForText:text]];
        NSMutableAttributedString *expandableText = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@...展开", truncatedText]];
        [expandableText addAttribute:NSForegroundColorAttributeName value:[UIColor grayColor] range:NSMakeRange(0, truncatedText.length)];
        [expandableText addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:14] range:NSMakeRange(0, truncatedText.length)];
        [expandableText addAttribute:NSForegroundColorAttributeName value:[UIColor blueColor] range:NSMakeRange(truncatedText.length, 5)];
        [expandableText addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:14] range:NSMakeRange(truncatedText.length, 5)];
        self.replyTextView.attributedText = expandableText;
    } else if (lineCount > 3 && self.isExpanded) {
        NSMutableAttributedString *fullTextWithCollapse = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@ 收起", text]];
        [fullTextWithCollapse addAttribute:NSForegroundColorAttributeName value:[UIColor grayColor] range:NSMakeRange(0, fullTextWithCollapse.length)];
        [fullTextWithCollapse addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:14] range:NSMakeRange(0, fullTextWithCollapse.length)];
        [fullTextWithCollapse addAttribute:NSForegroundColorAttributeName value:[UIColor blueColor] range:NSMakeRange(fullTextWithCollapse.length - 2, 2)];
        [fullTextWithCollapse addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:14] range:NSMakeRange(fullTextWithCollapse.length - 2, 2)];
        self.replyTextView.attributedText = fullTextWithCollapse;
    }

    [self.replyTextView sizeToFit];
}

- (NSUInteger)truncatedTextIndexForText:(NSString *)text {
    // 确保字体不为 nil
    UIFont *font = self.replyTextView.font ?: [UIFont systemFontOfSize:14];
    CGFloat maxHeight = font.lineHeight * 3;

    NSString *substring = text;
    for (NSInteger i = text.length - 1; i >= 0; i--) {
        substring = [text substringToIndex:i];
        CGSize substringSize = [substring boundingRectWithSize:CGSizeMake(323, CGFLOAT_MAX)
                                                       options:NSStringDrawingUsesLineFragmentOrigin
                                                    attributes:@{NSFontAttributeName: font}
                                                       context:nil].size;
        if (substringSize.height <= maxHeight) {
            return i;
        }
    }
    return text.length;
}


- (void)toggleExpandCollapse {
    NSDictionary *info = @{@"cell":self};
    [[NSNotificationCenter defaultCenter] postNotificationName:@"LongcellChange" object:nil userInfo:info];
}

- (void)setupViews {
    self.avatar = [[UIImageView alloc] init];
    self.avatar.clipsToBounds = YES;
    self.avatar.layer.cornerRadius = 15;
    [self.contentView addSubview:self.avatar];
    
    self.usernameLabel = [[UILabel alloc] init];
    self.usernameLabel.font = [UIFont boldSystemFontOfSize:18];
    self.usernameLabel.textColor = [UIColor blackColor];
    [self.contentView addSubview:self.usernameLabel];

    self.commentText = [[UITextView alloc] init];
    self.commentText.font = [UIFont systemFontOfSize:16];
    self.commentText.textColor = [UIColor blackColor];
    self.commentText.userInteractionEnabled = NO;
    self.commentText.scrollEnabled = NO;
    [self.contentView addSubview:self.commentText];
    
    self.replyTextView = [[UITextView alloc] init];
    self.replyTextView.font = [UIFont systemFontOfSize:14];
    self.replyTextView.textColor = [UIColor grayColor];
    self.replyTextView.userInteractionEnabled = NO;
    self.replyTextView.scrollEnabled = NO;
    [self.contentView addSubview:self.replyTextView];

    self.dateLabel = [[UILabel alloc] init];
    self.dateLabel.font = [UIFont systemFontOfSize:12];
    self.dateLabel.textColor = [UIColor lightGrayColor];
    [self.contentView addSubview:self.dateLabel];

    self.likeButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.likeButton addTarget:self action:@selector(clickBtn:) forControlEvents:UIControlEventTouchUpInside];
    [self.likeButton setTitleColor:[UIColor grayColor] forState:UIControlStateNormal];
    [self.likeButton setImage:[UIImage imageNamed:@"dianzan-3.png"] forState:UIControlStateNormal];
    [self.likeButton setImage:[UIImage imageNamed:@"dianzan-4.png"] forState:UIControlStateSelected];
    [self.contentView addSubview:self.likeButton];
    
}

-(void)clickBtn:(UIButton *)sender {
    sender.selected = !sender.selected;
}

- (void)setupConstraints {
    [self.avatar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.equalTo(@30);
        make.top.equalTo(self.contentView).offset(15);
        make.left.equalTo(self.contentView).offset(10);
    }];
    
    [self.usernameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView).offset(10);
        make.left.equalTo(self.avatar.mas_right).offset(10);
        make.right.lessThanOrEqualTo(self.likeButton.mas_left).offset(-10);
    }];

    [self.likeButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.contentView).offset(-10);
        make.right.equalTo(self.contentView).offset(-10);
        make.width.equalTo(@30);
        make.height.equalTo(@20);
    }];
    
    [self.commentText mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.usernameLabel.mas_bottom).offset(5);
        make.left.equalTo(self.usernameLabel);
        make.right.equalTo(self.contentView).offset(-20);
    }];
    
    [self.replyTextView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.commentText.mas_bottom);
        make.left.equalTo(self.commentText.mas_left);
        make.right.equalTo(self.contentView).offset(-20);
        make.bottom.equalTo(self.contentView).offset(-30);
    }];
    
    [self.dateLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.replyTextView.mas_bottom).offset(5);
        make.left.equalTo(self.contentView).offset(10);
    }];
}

+ (CGFloat)heightForComment:(LongComment *)comment {
    CGFloat height = 80;
    UIFont *usernameFont = [UIFont boldSystemFontOfSize:18];
    UIFont *commentFont = [UIFont systemFontOfSize:16];

    CGSize maxTextWidth = CGSizeMake(323, CGFLOAT_MAX);

    CGRect usernameRect = [comment.author boundingRectWithSize:maxTextWidth
                                                       options:NSStringDrawingUsesLineFragmentOrigin
                                                    attributes:@{NSFontAttributeName: usernameFont}
                                                       context:nil];
    height += usernameRect.size.height;
    CGRect commentTextRect = [comment.content boundingRectWithSize:maxTextWidth
                                                           options:NSStringDrawingUsesLineFragmentOrigin
                                                        attributes:@{NSFontAttributeName: commentFont}
                                                           context:nil];
    height += commentTextRect.size.height;
    if (comment.replyTo) {
        UIFont *replyFont = [UIFont systemFontOfSize:14];
        NSString *replyText = [NSString stringWithFormat:@"// %@：%@", comment.replyTo.author, comment.replyTo.content];
        CGRect replyTextRect = [replyText boundingRectWithSize:maxTextWidth
                                                       options:NSStringDrawingUsesLineFragmentOrigin
                                                    attributes:@{NSFontAttributeName: replyFont}
                                                       context:nil];
        height += replyTextRect.size.height;
    }
    return height;
}

@end
