//
//  LogTableViewCell.h
//  SpaceAlert
//
//  Created by Jacob Davenport on 11/23/2016.
//
//

#import <UIKit/UIKit.h>

@interface LogTableViewCell : UITableViewCell
@property (assign, nonatomic) IBOutlet UILabel *timeLabel;
@property (assign, nonatomic) IBOutlet UILabel *eventLabel;
@property (assign, nonatomic) IBOutlet UILabel *walkthroughLabel;

@end
