#import "CommentTableViewCell.h"
#import "ShortComment.h"
#import "Masonry.h"
#import "SDWebImage.h"
#import "ReplyTo.h"
#import "NSDate+Format.h"

@implementation CommentTableViewCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupViews];
        [self setupConstraints];
    }
    return self;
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
    self.commentText.editable = NO;
    self.commentText.contentInset = UIEdgeInsetsZero;
    self.commentText.scrollEnabled = NO;
    [self.contentView addSubview:self.commentText];
    
    self.replyTextView = [[UITextView alloc] init];
    self.replyTextView.font = [UIFont systemFontOfSize:14];
    self.replyTextView.textColor = [UIColor grayColor];
    self.replyTextView.editable = NO;
    self.replyTextView.textContainer.lineBreakMode = NSLineBreakByTruncatingTail;
    self.replyTextView.textContainer.maximumNumberOfLines = 0;
    self.replyTextView.scrollEnabled = NO;
    self.replyTextView.delegate = self;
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

- (void)clickBtn:(UIButton *)sender {
    self.isLike = !self.isLike;
    sender.selected = self.isLike;
}

- (void)setComment:(ShortComment *)comment {
    _comment = comment;
    NSURL *url = [NSURL URLWithString:comment.avatar];
    [self.avatar sd_setImageWithURL:url];
    self.usernameLabel.text = comment.author;
    self.commentText.text = comment.content;
    [self.likeButton setTitle:[NSString stringWithFormat:@"%ld", comment.likes] forState:UIControlStateNormal];
    [self.likeButton setTitle:[NSString stringWithFormat:@"%ld", comment.likes + 1] forState:UIControlStateSelected];
    self.dateLabel.text = [NSDate formattedDateStringFromInterval:comment.time];
    self.isExpanded = comment.isExpanded;
    self.likeButton.selected = comment.isLike;
    self.isLike = comment.isLike;
    self.replyTextView.hidden = NO;
    if (comment.replyTo) {
        NSString *replyText = [NSString stringWithFormat:@"// %@：%@", comment.replyTo.author, comment.replyTo.content];
        [self updateReplyTextViewWithText:replyText];
    } else {
        self.replyTextView.hidden = YES;
    }

}

- (void)updateReplyTextViewWithText:(NSString *)text {
    self.replyTextView.hidden = NO;
    self.replyTextView.text = text;

    CGSize size = [self.replyTextView sizeThatFits:CGSizeMake(310, CGFLOAT_MAX)];
    CGFloat lineCount = floor(size.height / self.replyTextView.font.lineHeight);
    
    NSMutableAttributedString *attributedText;
    if (lineCount > 3 && !self.isExpanded) {
        NSString *truncatedText = [text substringToIndex:[self truncatedTextIndexForText:text]];
        attributedText = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@...展开", truncatedText]];
        [attributedText addAttribute:NSForegroundColorAttributeName value:[UIColor grayColor] range:NSMakeRange(0, truncatedText.length)];
        [attributedText addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:14] range:NSMakeRange(0, truncatedText.length)];
        
        NSString *expandText = @"...展开";
        [attributedText addAttribute:NSForegroundColorAttributeName value:[UIColor blueColor] range:NSMakeRange(truncatedText.length, expandText.length)];
        [attributedText addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:14] range:NSMakeRange(truncatedText.length, expandText.length)];

        NSURL *expandURL = [NSURL URLWithString:@"expand"];
        [attributedText addAttribute:NSLinkAttributeName value:expandURL range:NSMakeRange(truncatedText.length, expandText.length)];
        self.replyTextView.attributedText = attributedText;
    } else if (lineCount > 3 && self.isExpanded) {
        attributedText = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"%@ 收起", text]];
        [attributedText addAttribute:NSForegroundColorAttributeName value:[UIColor grayColor] range:NSMakeRange(0, attributedText.length - 2)];
        [attributedText addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:14] range:NSMakeRange(0, attributedText.length - 2)];

        [attributedText addAttribute:NSForegroundColorAttributeName value:[UIColor blueColor] range:NSMakeRange(attributedText.length - 2, 2)];
        [attributedText addAttribute:NSFontAttributeName value:[UIFont systemFontOfSize:14] range:NSMakeRange(attributedText.length - 2, 2)];
        

        NSURL *collapseURL = [NSURL URLWithString:@"collapse"];
        [attributedText addAttribute:NSLinkAttributeName value:collapseURL range:NSMakeRange(attributedText.length - 2, 2)];
        self.replyTextView.attributedText = attributedText;
    } else {
        self.replyTextView.text = text;
    }

    
    [self.replyTextView sizeToFit];
}

#pragma mark - UITextView delegate method
// 响应链接点击事件
- (BOOL)textView:(UITextView *)textView shouldInteractWithURL:(NSURL *)URL inRange:(NSRange)characterRange {
    if ([URL.absoluteString isEqualToString:@"expand"]) {
        // 触发展开
        [self toggleExpandCollapse];
        return NO;  // 防止默认的URL行为
    } else if ([URL.absoluteString isEqualToString:@"collapse"]) {
        // 触发收起
        [self toggleExpandCollapse];
        return NO;  // 防止默认的URL行为
    }
    return YES;
}
- (NSUInteger)truncatedTextIndexForText:(NSString *)text {
    // 获取字体和最大高度
    UIFont *font = self.replyTextView.font?: [UIFont systemFontOfSize:14];
    CGFloat maxHeight = font.lineHeight * 3;
    
    // 容纳 "...展开" 的宽度预估
    NSString *expandSuffix = @"...展开";
    
    NSString *substring = text;
    for (NSInteger i = text.length - 1; i >= 0; i--) {
        substring = [text substringToIndex:i];
        // 当前子串后加上 "...展开"
        NSString *truncatedText = [substring stringByAppendingString:expandSuffix];
        // 计算剩余文字的显示大小（包括...展开）
        CGSize substringSize = [truncatedText boundingRectWithSize:CGSizeMake(310, CGFLOAT_MAX)
                                                          options:NSStringDrawingUsesLineFragmentOrigin
                                                       attributes:@{NSFontAttributeName: font}
                                                          context:nil].size;
        // 如果高度小于等于最大高度，返回当前索引
        if (substringSize.height <= maxHeight) {
            return i;
        }
    }
    return text.length;
}


- (void)toggleExpandCollapse {
   
        NSDictionary *info = @{@"cell":self,@"commentID":@(self.comment.commentId),@"isLike":@(self.isLike)};
        [[NSNotificationCenter defaultCenter] postNotificationName:@"cellChange" object:nil userInfo:info];
    
}

- (void)setupConstraints {
    [self.avatar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.equalTo(@30);
        make.top.equalTo(self.contentView).offset(15);
        make.left.equalTo(self.contentView).offset(10);
    }];
    
    [self.usernameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.avatar);
        make.height.equalTo(@30);
        make.left.equalTo(self.avatar.mas_right).offset(10);
    }];

    [self.likeButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.contentView).offset(-10);
        make.right.equalTo(self.contentView).offset(-10);
        make.width.equalTo(@30);
        make.height.equalTo(@20);
    }];
    
    [self.commentText mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.usernameLabel.mas_bottom);
        make.left.equalTo(self.usernameLabel);
        make.right.equalTo(self.contentView).offset(-20);
    }];
    
    [self.replyTextView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.commentText.mas_bottom);
        make.left.equalTo(self.commentText.mas_left);
        make.right.equalTo(self.contentView).offset(-20);
        make.bottom.equalTo(self.contentView).offset(-15);
    }];
    
    [self.dateLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.contentView).offset(-3);
        make.height.equalTo(@20);
        make.left.equalTo(self.contentView).offset(10);
    }];
}

+ (CGFloat)heightForComment:(ShortComment *)comment {
    CGFloat height = 80;
    UIFont *usernameFont = [UIFont boldSystemFontOfSize:18];
    UIFont *commentFont = [UIFont systemFontOfSize:16];

    CGSize maxTextWidth = CGSizeMake(310, CGFLOAT_MAX);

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
        if (comment.isExpanded) {
            
            CGRect replyTextRect = [replyText boundingRectWithSize:maxTextWidth
                                                           options:NSStringDrawingUsesLineFragmentOrigin
                                                        attributes:@{NSFontAttributeName: replyFont}
                                                           context:nil];
            height += replyTextRect.size.height;
        } else {
            CGFloat lineHeight = replyFont.lineHeight;
            CGFloat maxHeight = lineHeight * 3; 
            CGRect replyTextRect = [replyText boundingRectWithSize:maxTextWidth
                                                           options:NSStringDrawingUsesLineFragmentOrigin
                                                        attributes:@{NSFontAttributeName: replyFont}
                                                           context:nil];
            height += MIN(replyTextRect.size.height, maxHeight);
        }
    }
    return height;
}

@end
