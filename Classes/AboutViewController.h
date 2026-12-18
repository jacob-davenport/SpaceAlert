//
//  AboutViewController.h
//  SpaceAlert
//
//  Created by Jacob Davenport on 10/25/2010.
//  Copyright 2010 Play Again Games, LLC. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>

@interface AboutViewController : UIViewController {
	AVAudioPlayer *currentSoundSample;
}

-(IBAction)sampleSound:(id)sender;
-(IBAction)buyLink:(id)sender;
-(void)viewActivated:(NSString *)changeInformation;

@end
