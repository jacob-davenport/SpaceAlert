//
//  SetupViewController.m
//  SpaceAlert
//
//  Created by Jacob Davenport on 10/25/2010.
//  Copyright 2010 Play Again Games, LLC. All rights reserved.
//

#import "SetupViewController.h"
#import "RunningViewController.h"
#import "UserValues.h"

@implementation SetupViewController
@synthesize threatLevelLabel;
@synthesize incomingDataLabel;
@synthesize dataTransferLabel;
@synthesize communicationsDownLabel;
@synthesize difficultyBonusLabel;
@synthesize missionLengthLabel;
@synthesize threatLevelSlider;
@synthesize incomingDataSlider;
@synthesize dataTransferSlider;
@synthesize communicationsDownSlider;
@synthesize missionLengthSlider;
@synthesize possibleMissionTypes;
@synthesize missionButton;
@synthesize soundButton;
@synthesize missionPickerView;
@synthesize soundPickerView;
@synthesize possibleSoundDirectories;

-(IBAction)threatLevelChanged:(id)sender {
	UISlider *slider = (UISlider *)sender;
	UserValues *savedUserValues = [UserValues sharedValues];   
	NSInteger threatLevel = (int)(slider.value + 0.5f);
	if (savedUserValues.missionLength < 9 && threatLevel >= 4) {
		[threatLevelSlider setValue:4 animated:YES];
		threatLevel = 4;
	}
	NSString *newText = [[NSString alloc] initWithFormat:@"%ld", (long)threatLevel];
	threatLevelLabel.text = newText;
	[newText release];
	savedUserValues.threatLevel = threatLevel;
	[missionButton setTitle:@"Custom Mission" forState:UIControlStateNormal];
	[self setDifficultyBonus];
}

-(IBAction)incomingDataChanged:(id)sender {
	UISlider *slider = (UISlider *)sender;
	UserValues *savedUserValues = [UserValues sharedValues];   
	NSInteger incomingData = (int)(slider.value + 0.5f);
	NSString *newText = [[NSString alloc] initWithFormat:@"%ld", (long)incomingData];
	incomingDataLabel.text = newText;
	[newText release];
	savedUserValues.incomingData = incomingData;
	[missionButton setTitle:@"Custom Mission" forState:UIControlStateNormal];
	[self setDifficultyBonus];
}

-(IBAction)dataTransferChanged:(id)sender {
	UISlider *slider = (UISlider *)sender;
	UserValues *savedUserValues = [UserValues sharedValues];   
	NSInteger dataTransfer = (int)(slider.value + 0.5f);
	NSString *newText = [[NSString alloc] initWithFormat:@"%ld", (long)dataTransfer];
	dataTransferLabel.text = newText;
	[newText release];
	savedUserValues.dataTransfer = dataTransfer;
	[missionButton setTitle:@"Custom Mission" forState:UIControlStateNormal];
	[self setDifficultyBonus];
}

-(IBAction)communicationsDownChanged:(id)sender {
	UISlider *slider = (UISlider *)sender;
	UserValues *savedUserValues = [UserValues sharedValues];   
	NSInteger communicationsDown = (int)(slider.value + 0.5f);
	NSString *newText = [[NSString alloc] initWithFormat:@"%ld", (long)communicationsDown];
	communicationsDownLabel.text = newText;
	[newText release];
	savedUserValues.communicationsDown = communicationsDown;
	[missionButton setTitle:@"Custom Mission" forState:UIControlStateNormal];
	[self setDifficultyBonus];
}

-(IBAction)missionLengthChanged:(id)sender {
	UISlider *slider = (UISlider *)sender;
	UserValues *savedUserValues = [UserValues sharedValues];   
	NSInteger missionLength = (int)(slider.value + 0.5f);
	NSString *newText = [[NSString alloc] initWithFormat:@"%ld", (long)missionLength];
	missionLengthLabel.text = newText;
	[newText release];
	savedUserValues.missionLength = missionLength;
	[missionButton setTitle:@"Custom Mission" forState:UIControlStateNormal];
	if (missionLength < 9 && savedUserValues.threatLevel > 4) {
		[threatLevelSlider setValue:4 animated:YES];
		[self threatLevelChanged:threatLevelSlider];
	}
	[self setDifficultyBonus];
}

- (void)setupPickers {
	possibleMissionTypes = [[NSArray arrayWithObjects:
							 @"Standard Mission, 4 Players",
							 @"Standard Mission, 5 Players",
							 @"Advanced Mission, 4 Players",
							 @"Advanced Mission, 5 Players",
							 @"Lone Wolf, 1 Player",
							 @"Custom Mission",
							 @"Training Mission",
							 nil
							] retain];
	possibleSoundDirectories = [[NSArray arrayWithObjects:
                             @"English -- Simone",
							 @"English -- Original",
                             @"French -- Philippe",
                             @"German -- Claudia",
                             @"German -- Original",
                             @"Spanish -- Juanlu",
                             @"Spanish -- Daniel",
                             @"Italian -- The Goblin",
                             @"Czech -- Ales",
                             @"Czech -- Original",
                             @"Russian -- Artem",
							 nil
							 ] retain];
}

-(IBAction)missionButtonPressed:(id)sender {
	missionPickerView.hidden = NO;
    missionButton.hidden = YES;
	soundPickerView.hidden = YES;
    soundButton.hidden = NO;
}

-(IBAction)soundButtonPressed:(id)sender {
	missionPickerView.hidden = YES;
    missionButton.hidden = NO;
	soundPickerView.hidden = NO;
    soundButton.hidden = YES;
}

-(IBAction)backgroundTouched:(id)sender {
	missionPickerView.hidden = YES;
    missionButton.hidden = NO;
	soundPickerView.hidden = YES;
    soundButton.hidden = NO;
}

- (NSInteger)numberOfComponentsInPickerView:(UIPickerView *)thisPickerView {
	return 1;
}

- (NSInteger)pickerView:(UIPickerView *)thisPickerView numberOfRowsInComponent:(NSInteger)component {
	if (thisPickerView == missionPickerView) {
		return [possibleMissionTypes count];
	}
	else if (thisPickerView == soundPickerView) {
		return [possibleSoundDirectories count];
	}
	else {
		NSLog(@"Unknown picker %@", thisPickerView);
	}
	return 0;
}

- (NSString *)pickerView:(UIPickerView *)thisPickerView titleForRow:(NSInteger)row forComponent:(NSInteger)component {
	if (thisPickerView == missionPickerView) {
		return [possibleMissionTypes objectAtIndex:row];
	}
	else if (thisPickerView == soundPickerView) {
		return [possibleSoundDirectories objectAtIndex:row];
	}
	else {
		NSLog(@"Unknown picker %@", thisPickerView);
	}
	return @"Error";
}

- (void)pickerView:(UIPickerView *)thisPickerView didSelectRow:(NSInteger)row inComponent:(NSInteger)component {
	thisPickerView.hidden = YES;
	
	if (thisPickerView == missionPickerView) {
		NSString *missionType = [possibleMissionTypes objectAtIndex:row];
		if ([missionType rangeOfString:@"Training"].location != NSNotFound) {
			[missionLengthSlider setValue:7 animated:YES];
			[self missionLengthChanged:missionLengthSlider];
			[threatLevelSlider setValue:3 animated:YES];
			[self threatLevelChanged:threatLevelSlider];
			[incomingDataSlider setValue:2 animated:YES];
			[self incomingDataChanged:incomingDataSlider];
			[dataTransferSlider setValue:2 animated:YES];
			[self dataTransferChanged:dataTransferSlider];
			[communicationsDownSlider setValue:0 animated:YES];
			[self communicationsDownChanged:communicationsDownSlider];
		}
		else if ([missionType rangeOfString:@"Standard"].location != NSNotFound) {
			[missionLengthSlider setValue:10 animated:YES];
			[self missionLengthChanged:missionLengthSlider];
			if ([missionType rangeOfString:@"4"].location != NSNotFound) {
				[threatLevelSlider setValue:7 animated:YES];
			}
			else {
				[threatLevelSlider setValue:8 animated:YES];
			}
			[self threatLevelChanged:threatLevelSlider];
			[incomingDataSlider setValue:2 animated:YES];
			[self incomingDataChanged:incomingDataSlider];
			[dataTransferSlider setValue:3 animated:YES];
			[self dataTransferChanged:dataTransferSlider];
			[communicationsDownSlider setValue:45 animated:YES];
			[self communicationsDownChanged:communicationsDownSlider];
		}
		else if ([missionType rangeOfString:@"Advanced"].location != NSNotFound) {
			[missionLengthSlider setValue:14 animated:YES];
			[self missionLengthChanged:missionLengthSlider];
			if ([missionType rangeOfString:@"4"].location != NSNotFound) {
				[threatLevelSlider setValue:10 animated:YES];
			}
			else {
				[threatLevelSlider setValue:12 animated:YES];
			}
			[self threatLevelChanged:threatLevelSlider];
			[incomingDataSlider setValue:2 animated:YES];
			[self incomingDataChanged:incomingDataSlider];
			[dataTransferSlider setValue:6 animated:YES];
			[self dataTransferChanged:dataTransferSlider];
			[communicationsDownSlider setValue:50 animated:YES];
			[self communicationsDownChanged:communicationsDownSlider];
		}
		else if ([missionType rangeOfString:@"Lone"].location != NSNotFound) {
			[missionLengthSlider setValue:10 animated:YES];
			[self missionLengthChanged:missionLengthSlider];
			[threatLevelSlider setValue:7 animated:YES];
			[self threatLevelChanged:threatLevelSlider];
			[incomingDataSlider setValue:0 animated:YES];
			[self incomingDataChanged:incomingDataSlider];
			[dataTransferSlider setValue:0 animated:YES];
			[self dataTransferChanged:dataTransferSlider];
			[communicationsDownSlider setValue:0 animated:YES];
			[self communicationsDownChanged:communicationsDownSlider];
		}
		[missionButton setTitle:missionType forState:UIControlStateNormal];
	}
	else if (thisPickerView == soundPickerView) {
		NSString *soundDirectory = [possibleSoundDirectories objectAtIndex:row];
		[soundButton setTitle:soundDirectory forState:UIControlStateNormal];
		UserValues *savedUserValues = [UserValues sharedValues];
		savedUserValues.soundDirectory = soundDirectory;
	}
	else {
		NSLog(@"Unknown picker %@", thisPickerView);
	}

    missionButton.hidden = NO;
    soundButton.hidden = NO;
}

- (void)setDifficultyBonus {
	UserValues *savedUserValues = [UserValues sharedValues];
	int bonus = (
				 3.0 +
				 (savedUserValues.communicationsDown * 0.02) +
				 (savedUserValues.incomingData * -0.1) +
				 (savedUserValues.dataTransfer * -0.2) +
				 (savedUserValues.missionLength * -0.1) +
				 (savedUserValues.threatLevel * 0.1)
				);
	if (savedUserValues.missionLength < 9) {
		bonus = 0;
	}
	if (bonus < 0) {
		bonus = 0;
	}
	savedUserValues.difficultyBonus = bonus;
	NSString *newText = [[NSString alloc] initWithFormat:@"%d", bonus];
	difficultyBonusLabel.text = newText;
	[newText release];
	
}

- (void)viewDidLoad {
    [super viewDidLoad];
	[self setupPickers];
	UserValues *savedUserValues = [UserValues sharedValues];   
	savedUserValues.threatLevel = 8;
	savedUserValues.incomingData = 2;
	savedUserValues.dataTransfer = 3;
	savedUserValues.communicationsDown = 45;
	savedUserValues.difficultyBonus = 2;
	savedUserValues.missionLength = 10;
	savedUserValues.soundDirectory = @"English -- Simone";
	savedUserValues.programStatus = @"setup";
	
	UITabBarItem *thirdTab = [savedUserValues.mainTabBar.items objectAtIndex:2];
	[thirdTab setTitle:@"Play"];
	[thirdTab setImage:[UIImage imageNamed:@"Triangle-Right.png"]];
}

-(void)viewActivated:(NSString *)changeInformation {
    [UIApplication sharedApplication].idleTimerDisabled = NO;
	UserValues *savedUserValues = [UserValues sharedValues];   
	if (![savedUserValues.programStatus isEqualToString:@"setup"] && savedUserValues.runningView) {
		[(RunningViewController *)savedUserValues.runningView abortMission];
	}
    UITabBarItem *firstTab = [savedUserValues.mainTabBar.items objectAtIndex:0];
	[firstTab setTitle:@"Setup"];
}

- (void)didReceiveMemoryWarning {
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
}

- (void)viewDidUnload {
    [super viewDidUnload];
}

- (void)dealloc {
    [super dealloc];
	[possibleMissionTypes release];
	[threatLevelLabel release];
	[incomingDataLabel release];
	[missionLengthLabel release];
	[threatLevelSlider release];
	[incomingDataSlider release];
	[missionLengthSlider release];
	[missionPickerView release];
	[missionButton release];
	[soundButton release];
	[possibleMissionTypes release];
	[possibleSoundDirectories release];
}


@end
