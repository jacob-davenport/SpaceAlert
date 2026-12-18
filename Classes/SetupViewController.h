//
//  SetupViewController.h
//  SpaceAlert
//
//  Created by Jacob Davenport on 10/25/2010.
//  Copyright 2010 Play Again Games, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>


@interface SetupViewController : UIViewController <UIPickerViewDelegate, UIPickerViewDataSource> {
	UILabel *threatLevelLabel;
	UILabel *incomingDataLabel;
	UILabel *dataTransferLabel;
	UILabel *communicationsDownLabel;
	UILabel *missionLengthLabel;
	UILabel *difficultyBonusLabel;
	IBOutlet UIPickerView *missionPickerView;
	IBOutlet UIPickerView *soundPickerView;
	UIButton *missionButton;
	UIButton *soundButton;
	UISlider *threatLevelSlider;
	UISlider *incomingDataSlider;
	UISlider *dataTransferSlider;
	UISlider *communicationsDownSlider;
	UISlider *missionLengthSlider;
	NSArray *possibleMissionTypes;
	NSArray *possibleSoundDirectories;
}
@property (nonatomic, retain) IBOutlet UILabel *threatLevelLabel;
@property (nonatomic, retain) IBOutlet UILabel *incomingDataLabel;
@property (nonatomic, retain) IBOutlet UILabel *dataTransferLabel;
@property (nonatomic, retain) IBOutlet UILabel *communicationsDownLabel;
@property (nonatomic, retain) IBOutlet UILabel *difficultyBonusLabel;
@property (nonatomic, retain) IBOutlet UILabel *missionLengthLabel;
@property (nonatomic, retain) IBOutlet UISlider *threatLevelSlider;
@property (nonatomic, retain) IBOutlet UISlider *incomingDataSlider;
@property (nonatomic, retain) IBOutlet UISlider *dataTransferSlider;
@property (nonatomic, retain) IBOutlet UISlider *communicationsDownSlider;
@property (nonatomic, retain) IBOutlet UISlider *missionLengthSlider;
@property (nonatomic, retain) IBOutlet UIButton *missionButton;
@property (nonatomic, retain) IBOutlet UIButton *soundButton;
@property (nonatomic, retain) UIPickerView *missionPickerView;
@property (nonatomic, retain) UIPickerView *soundPickerView;
@property (nonatomic, retain) NSArray *possibleMissionTypes;
@property (nonatomic, retain) NSArray *possibleSoundDirectories;
-(IBAction)threatLevelChanged:(id)sender;
-(IBAction)incomingDataChanged:(id)sender;
-(IBAction)dataTransferChanged:(id)sender;
-(IBAction)communicationsDownChanged:(id)sender;
-(IBAction)missionLengthChanged:(id)sender;
-(IBAction)missionButtonPressed:(id)sender;
-(IBAction)soundButtonPressed:(id)sender;
-(IBAction)backgroundTouched:(id)sender;
-(void)setupPickers;
-(void)viewActivated:(NSString *)changeInformation;
-(void)setDifficultyBonus;

@end
