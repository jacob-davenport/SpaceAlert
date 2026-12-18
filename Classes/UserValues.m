//
//  UserValues.m
//  SpaceAlert
//
//  Created by Jacob Davenport on 11/20/2010.
//  Copyright 2010 Play Again Games, LLC. All rights reserved.
//

#import "UserValues.h"

static UserValues *sharedUserValues = nil;

@implementation UserValues

@synthesize threatLevel, incomingData, dataTransfer, communicationsDown, difficultyBonus, missionLength, soundDirectory, programStatus, mainTabBar, runningView;

#pragma mark Singleton Methods
+ (id)sharedValues {
	@synchronized(self) {
		if (sharedUserValues == nil)
			sharedUserValues = [[super allocWithZone:NULL] init];
	}
	return sharedUserValues;
}

+ (id)allocWithZone:(NSZone *)zone {
	return [[self sharedValues] retain];
}

- (id)copyWithZone:(NSZone *)zone {
	return self;
}

- (id)retain {
	return self;
}

- (NSUInteger)retainCount {
	return NSUIntegerMax; //denotes an object that cannot be released
}

- (oneway void)release {
	// never release
}

- (id)autorelease {
	return self;
}

@end
