//
//  UserValues.h
//  SpaceAlert
//
//  Created by Jacob Davenport on 11/20/2010.
//  Copyright 2010 Play Again Games, LLC. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface UserValues : NSObject {
	NSInteger threatLevel;
	NSInteger incomingData;
	NSInteger dataTransfer;
	NSInteger communicationsDown;
	NSInteger difficultyBonus;
	NSInteger missionLength;
	NSString *soundDirectory;
	NSString *programStatus;
	UITabBar *mainTabBar;
	UIViewController *runningView;
}

@property (nonatomic, assign) NSInteger threatLevel;
@property (nonatomic, assign) NSInteger incomingData;
@property (nonatomic, assign) NSInteger dataTransfer;
@property (nonatomic, assign) NSInteger communicationsDown;
@property (nonatomic, assign) NSInteger difficultyBonus;
@property (nonatomic, assign) NSInteger missionLength;
@property (nonatomic, assign) NSString *soundDirectory;
@property (nonatomic, assign) NSString *programStatus;
@property (nonatomic, assign) UITabBar *mainTabBar;
@property (nonatomic, assign) UIViewController *runningView;

+(id)sharedValues;

@end
