//
//  RunningViewController.h
//  SpaceAlert
//
//  Created by Jacob Davenport on 10/25/2010.
//  Copyright 2010 Play Again Games, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import "LogTableViewCell.h"

static const int ROWS_IN_TABLE = 100;

@interface RunningViewController : UIViewController <UITableViewDelegate, UITableViewDataSource> {
	UILabel *timerLabel;
	UILabel *eventLabel;
	UILabel *pausedLabel;
	UITableView *tableView;
	NSString *soundPath;
	NSInteger missionMilliSeconds;
	NSInteger currentStep;
	NSTimer *missionTimer;
    Boolean timerIsRunning;
	NSMutableArray *threats;
	NSMutableArray *threatSounds;
    NSMutableArray *queuedSounds;
	NSMutableDictionary *missionData;
	NSMutableDictionary *missionSounds;
	NSMutableArray *usedTimeRanges;
	NSMutableArray *pastMissionData;
	NSMutableArray *existingThreats;
	NSMutableArray *existingRockets;
	AVAudioPlayer *currentSound;
	UIButton *button0;
	UIButton *button1;
	UIButton *button2;
	UIButton *button3;
	UIButton *button4;
	UIButton *button5;
	UIButton *button6;
	UIButton *button7;
	UIButton *button8;
	UIButton *button9;
	NSArray *multiButtons;
	NSInteger delayOnTurn;
	NSInteger rocketsLeft;
	NSMutableArray *visualPoints;
	NSInteger multiButtonFree;
	Boolean earlyHyperspace;
    Boolean shortMission;
    NSMutableDictionary *eventTexts;
}
@property (nonatomic, retain) IBOutlet UILabel *timerLabel;
@property (nonatomic, retain) IBOutlet UILabel *eventLabel;
@property (nonatomic, retain) IBOutlet UILabel *pausedLabel;
@property (retain) IBOutlet UITableView *tableView;
@property (nonatomic, retain) IBOutlet UIButton *button0;
@property (nonatomic, retain) IBOutlet UIButton *button1;
@property (nonatomic, retain) IBOutlet UIButton *button2;
@property (nonatomic, retain) IBOutlet UIButton *button3;
@property (nonatomic, retain) IBOutlet UIButton *button4;
@property (nonatomic, retain) IBOutlet UIButton *button5;
@property (nonatomic, retain) IBOutlet UIButton *button6;
@property (nonatomic, retain) IBOutlet UIButton *button7;
@property (nonatomic, retain) IBOutlet UIButton *button8;
@property (nonatomic, retain) IBOutlet UIButton *button9;
@property (nonatomic, retain) AVAudioPlayer *currentSound;

- (void)resetVariables;
- (void)setupMission;
- (void)runTimer;
- (void)updateTimer;
- (NSString *)timerString;
- (void)addEvent:(NSString *)newEvent;
- (void)setMissionEvent:(int)time eventString:(NSString *)eventName;
- (void)setMissionEvent:(int)time sound:(NSString *)soundName;
- (void)setMissionEvent:(int)time eventString:(NSString *)eventName sound:(NSString *)soundName;
- (int)setMissionEventBetween:(int)startTime andTime:(int)endTime eventString:(NSString *)eventName sound:(NSString *)soundName;
- (void)setDataTransferBetween:(int)startTime andTime:(int)endTime;
- (int)startTimeForEventBetween:(int)startTime andTime:(int)endTime duration:(int)eventDuration;
- (AVAudioPlayer *)soundPlayer:(NSString *)fileName;
- (void)viewActivated:(NSString *)changeInformation;
- (void)pauseMission;
- (void)resumeMission;
- (void)abortMission;
- (void)queueSound:(NSString *)soundName;
- (void)queueTurnSound:(int)turn;
- (void)changeToSetupMode;
- (void)changeMiddleButtonToPlay;
- (void)walkThrough;
- (void)nextStep;
- (void)addMessageNoScrollYet:(NSString *)message;
- (void)addMessage:(NSString *)message;
- (void)buttonPressed:(id)sender;
- (void)hideAllMultiButtons;
- (void)showMultiButton:(NSString *)action;
- (void)hyperspaceButton;
- (void)scrollTableView;
- (void)runQueuedSounds;
- (void)loadEventTexts;
- (NSString *)eventText:(NSString *)givenText;

@end
