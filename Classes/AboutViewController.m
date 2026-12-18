//
//  AboutViewController.m
//  SpaceAlert
//
//  Created by Jacob Davenport on 10/25/2010.
//  Copyright 2010 Play Again Games, LLC. All rights reserved.
//

#import "AboutViewController.h"
#import "RunningViewController.h"
#import "UserValues.h"

@implementation AboutViewController

-(void)viewActivated:(NSString *)changeInformation {
	UserValues *savedUserValues = [UserValues sharedValues];
	if (![savedUserValues.programStatus isEqualToString:@"running"]) {
		[(RunningViewController *)savedUserValues.runningView pauseMission];
	}
}

-(IBAction)buyLink:(id)sender {
	NSURL *url;
	if ([[sender titleForState:UIControlStateNormal] isEqualToString:@"Space Alert"]) {
		url = [NSURL URLWithString:@"http://czechgames.com/en/space-alert"];
	}
	else if ([[sender titleForState:UIControlStateNormal] isEqualToString:@"New Frontier"]) {
		url = [NSURL URLWithString:@"http://czechgames.com/en/space-alert-the-new-frontier"];
	}
	else {
		url = [NSURL URLWithString:@"http://www.playagaingames.com/games/space-alert-mission-generator"];
	}
	
	if (![[UIApplication sharedApplication] openURL:url]) {
		NSLog(@"%@%@",@"Failed to open url:",[url description]);
	}
}

-(IBAction)sampleSound:(id)sender {

	UserValues *savedUserValues = [UserValues sharedValues];   
	NSString *soundPath = savedUserValues.soundDirectory;
	
	NSString *sounds;
	NSString *buttonName = [sender titleForState:UIControlStateNormal];
   
	if ([buttonName isEqualToString:@"Sample threat"]) {
		sounds = [NSString stringWithFormat:@"time_t_plus_3,threat,zone_blue,repeat,time_t_plus_3,threat,zone_blue"];
	}
	else if ([buttonName isEqualToString:@"Phase ends"]) {
		sounds = [NSString stringWithFormat:@"first_phase_ends,second_phase_begins"];
	}
	else if ([buttonName isEqualToString:@"Incoming data"]) {
		sounds = [NSString stringWithFormat:@"incoming_data"];
	}
	else if ([buttonName isEqualToString:@"Data transfer"]) {
		sounds = [NSString stringWithFormat:@"data_transfer"];
	}
	else if ([buttonName isEqualToString:@"Communications down"]) {
		sounds = [NSString stringWithFormat:@"communications_down,white_noise,communications_restored"];
	}
	else {
		NSLog(@"Unknown button.");
		return;
	}

	NSArray *listOfSounds = [sounds componentsSeparatedByString:@","];
	NSEnumerator *enumerator = [listOfSounds objectEnumerator];

    NSTimeInterval playTime = 0;
	if (currentSoundSample) {
		[currentSoundSample stop];
	}
	NSString *thisSound;
	while ((thisSound = [enumerator nextObject])) {
		NSString *soundFilePath = [[NSBundle mainBundle] pathForResource:thisSound ofType:@"mp3" inDirectory:soundPath];
		NSURL *soundFile = [NSURL fileURLWithPath:soundFilePath];
		NSError *error;
		AVAudioPlayer *actualSound = [[AVAudioPlayer alloc] initWithContentsOfURL:soundFile error:&error];
		currentSoundSample = actualSound;
        if (playTime == 0) {
            playTime = [currentSoundSample deviceCurrentTime];
        }
		if (actualSound == nil) {
			NSLog(@"Bad sound file: %@", [error description]);
		}
		else {
            NSTimeInterval playLength = [actualSound duration];
            if ([thisSound isEqualToString:@"white_noise"]) {
                actualSound.currentTime = 14;
                playLength -= 14;
            }
         	[actualSound playAtTime:playTime];
			playTime += playLength;
		}
	}
}

- (void)didReceiveMemoryWarning {
	[super didReceiveMemoryWarning];
}

- (void)viewDidUnload {
	[super viewDidUnload];
}

- (void)dealloc {
	[super dealloc];
}

@end
