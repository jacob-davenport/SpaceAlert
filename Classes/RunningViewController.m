//
//  RunningViewController.m
//  SpaceAlert
//
//  Created by Jacob Davenport on 10/25/2010.
//  Copyright 2010 Play Again Games, LLC. All rights reserved.
//

#import "RunningViewController.h"
#import "UserValues.h"

@implementation RunningViewController

@synthesize timerLabel, eventLabel, pausedLabel, tableView, currentSound;
@synthesize button0, button1, button2, button3, button4, button5, button6, button7, button8, button9;

- (void)loadView {
    [super loadView];
    self.tableView.rowHeight = 24;
    self.eventLabel.numberOfLines = 1;
    self.eventLabel.adjustsFontSizeToFitWidth = YES;
}

-(void)viewActivated:(NSString *)changeInformation {

    UserValues *savedUserValues = [UserValues sharedValues];
    if ([savedUserValues.programStatus isEqualToString:@"playing"]) {
        [self pauseMission];
    }
    else if ([savedUserValues.programStatus isEqualToString:@"pausing"]) {
        [self resumeMission];
    }
    else if ([savedUserValues.programStatus isEqualToString:@"walking"]) {
        [self nextStep];
    }
    else if ([savedUserValues.programStatus isEqualToString:@"setup"]) {

        [self loadEventTexts];

        self.pausedLabel.hidden = YES;
        self.timerLabel.text = @". . .";
        self.eventLabel.text = [self eventText:@"preparing mission"];

        int i;
        for (i=0; i < ROWS_IN_TABLE; i++) {
            [pastMissionData addObject:@""];
        }
        [self scrollTableView];

        [self performSelector:@selector(setupMission) withObject:nil afterDelay:0.0];

        [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayback error:nil];
    }
}

// -----------------

- (void)resetVariables {

    timerIsRunning = NO;
    shortMission = NO;
    missionMilliSeconds = 0;
    currentStep = 0;
    if (pastMissionData) {
        [pastMissionData removeAllObjects];
    }
    else {
        pastMissionData = [[[NSMutableArray alloc] initWithCapacity:40] retain];
    }
    [self scrollTableView];
    if (usedTimeRanges) {
        [usedTimeRanges removeAllObjects];
    }
    else {
        usedTimeRanges = [[[NSMutableArray alloc] initWithCapacity:30] retain];
    }
    if (missionData) {
        [missionData removeAllObjects];
    }
    else {
        missionData = [[[NSMutableDictionary alloc] initWithCapacity:30] retain];
    }
    if (missionSounds) {
        [missionSounds removeAllObjects];
    }
    else {
        missionSounds = [[[NSMutableDictionary alloc] initWithCapacity:120] retain];
    }
    if (threats) {
        [threats removeAllObjects];
    }
    else {
        threats = [[[NSMutableArray alloc] initWithCapacity:8] retain];
    }
    if (threatSounds) {
        [threatSounds removeAllObjects];
    }
    else {
        threatSounds = [[[NSMutableArray alloc] initWithCapacity:8] retain];
    }
    if (!queuedSounds) {
        queuedSounds = [[[NSMutableArray alloc] initWithCapacity:8] retain];
    }
    self.currentSound = NULL;
    [self hideAllMultiButtons];
}

- (void)setupMission {

    UserValues *savedUserValues = [UserValues sharedValues];
    savedUserValues.runningView = self;

    if (![savedUserValues.programStatus isEqualToString:@"setup"]) {
        return;
    }

    [self resetVariables];

    if (savedUserValues.missionLength <= 8) {
        shortMission = YES;
    }

    int i;
    for (i=0; i < ROWS_IN_TABLE; i++) {
        [pastMissionData addObject:@""];
    }
    [self scrollTableView];

    savedUserValues.programStatus = @"preparing";

    soundPath = savedUserValues.soundDirectory;

    int beginSecondPhase = 20500 + arc4random() % 3600;
    int beginThirdPhase = beginSecondPhase + 18000 + arc4random() % 4600;
    int missionEnd = (int)savedUserValues.missionLength * 6000;
    if (savedUserValues.missionLength > 10) {
        beginSecondPhase += (savedUserValues.missionLength - 10) * 2000;
        beginThirdPhase += (savedUserValues.missionLength - 10) * 2000;
    }

    [self setMissionEvent:0                         eventString:@"Begin first phase"               sound:@"begin_first_phase"];
    [self setMissionEvent:(beginSecondPhase - 6300) eventString:@"First phase ends in 1 minute"    sound:@"first_phase_ends_in_1_minute"];
    [self setMissionEvent:(beginSecondPhase - 2300) eventString:@"First phase ends in 20 seconds"  sound:@"first_phase_ends_in_20_seconds"];
    [self setMissionEvent:(beginSecondPhase - 1000) eventString:@"First phase ends in 7 seconds"   sound:@"first_phase_ends,second_phase_begins"];
    [self setMissionEvent:(beginSecondPhase -  300) eventString:@"Begin second phase"];

    if (!shortMission) {
        [self setMissionEvent:(beginThirdPhase - 6300) eventString:@"Second phase ends in 1 minute"   sound:@"second_phase_ends_in_1_minute"];
        [self setMissionEvent:(beginThirdPhase - 2300) eventString:@"Second phase ends in 20 seconds" sound:@"second_phase_ends_in_20_seconds"];
        [self setMissionEvent:(beginThirdPhase - 1100) eventString:@"Second phase ends in 7 seconds"  sound:@"second_phase_ends,third_phase_begins"];
        [self setMissionEvent:(beginThirdPhase - 300)  eventString:@"Begin third phase"];
    }
    [self setMissionEvent:missionEnd - 6000 eventString:@"Operation ends in 1 minute"    sound:@"operation_ends_in_1_minute"];
    [self setMissionEvent:missionEnd - 2000 eventString:@"Operation ends in 20 seconds" sound:@"operation_ends_in_20_seconds"];
    [self setMissionEvent:missionEnd -  700 eventString:@"Operation ends in 7 seconds"  sound:@"operation_ends"];
    [self setMissionEvent:missionEnd        eventString:@"Operation has ended"];

    for (i = 0; i < 8; i++) {
        [threats addObject:[NSNumber numberWithInt:0]];
        [threatSounds addObject:[NSNumber numberWithInt:0]];
    }

    int highestAllowedThreatLevel = (savedUserValues.threatLevel > 4 ? 2 : 1);
    int highestAllowedThreatNumber = 8;
    if (shortMission) {
        highestAllowedThreatNumber = 4;
        if (savedUserValues.threatLevel > 4) {
            savedUserValues.threatLevel = 4;
        }
    }

    int inPhase = 0;
    int numberOfThreatsTotal = 0;
    for (i = 0; i < savedUserValues.threatLevel; i++) {
        Boolean redo = YES;
        while (redo) {
            int threatNumber;
            if (inPhase == 0 || shortMission) {
                threatNumber = arc4random() % highestAllowedThreatNumber;
                if (threatNumber < 4) {
                    inPhase = 2;
                }
                else {
                    inPhase = 1;
                }
            }
            else {
                threatNumber = arc4random() % 4;
                if (inPhase == 1) {
                    threatNumber += 4;
                }
            }
            NSNumber* newLevelAtThatThreatNumber = [NSNumber numberWithInt:[[threats objectAtIndex:threatNumber] intValue] + 1];
            if ([newLevelAtThatThreatNumber intValue] <= highestAllowedThreatLevel) {
                [threats replaceObjectAtIndex:threatNumber withObject:newLevelAtThatThreatNumber];
                redo = NO;
                if ([newLevelAtThatThreatNumber intValue] == 1) {
                    numberOfThreatsTotal++;
                }
                inPhase = 3 - inPhase;
            }
        }
    }

    NSMutableArray* zoneOrder = [NSMutableArray array];

    int j;
    for (i = 0; i < 2; i++) {

        for (j = (shortMission ? 1 : 0); j < 4; j++) {
            [zoneOrder insertObject:[NSNumber numberWithInt:j] atIndex:0];
        }

        // Shuffle each set of four.
        j = (shortMission ? 3 : 4);
        while (j > 1) {
            int k = arc4random() % j;
            j--;
            [zoneOrder exchangeObjectAtIndex:j withObjectAtIndex:k];
        }
    }
    if ([[zoneOrder objectAtIndex:3] intValue] == [[zoneOrder objectAtIndex:4] intValue]) {
        // We don't want two in a row at the same zone.
        [zoneOrder exchangeObjectAtIndex:4 withObjectAtIndex:5];
    }

    Boolean ambushThreatFound = shortMission;
    int threatsInPhase = 0;
    for (i = 0; i < (shortMission ? 4 : 8); i++) {
        if (i == 4) {
            threatsInPhase = 0;
        }
        int threatValue = [[threats objectAtIndex:i] intValue];
        if (threatValue > 0) {

            int zoneUsed = [[zoneOrder objectAtIndex:0] intValue];

            int timeOfThreat = (threatsInPhase * 2) + 1;
            threatsInPhase++;
            if (i < 4) {
                timeOfThreat *= beginSecondPhase;
            }
            else {
                timeOfThreat *= (beginThirdPhase - beginSecondPhase);
            }
            timeOfThreat /= 16;
            if (i >= 4) {
                timeOfThreat +=  beginSecondPhase;
            }
            if ((i == 3 || i == 7) && threatValue == 1 && zoneUsed > 0 && ((arc4random() % 6) < 2) && !ambushThreatFound) {
                // Ambush threat
                if (i == 3) {
                    timeOfThreat = (beginSecondPhase - 5000);
                }
                else if (i == 7) {
                    timeOfThreat = (beginThirdPhase - 5000);
                }
                ambushThreatFound = YES;
            }
            timeOfThreat += arc4random() % 1000;

            NSMutableString *threatName = [NSMutableString stringWithFormat:@"T+%d ", (i + 1)];
            NSMutableString *threatSound = [NSMutableString stringWithFormat:@"time_t_plus_%d", (i + 1)];

            if (i == 0 && threatValue == 2 && zoneUsed != 1) {
                // It's impossible to handle some serious threats that start on T+1 in anything but the white zone.
                zoneUsed = 1;
                j = 1;
                while (j < [zoneOrder count]) {
                    if ([[zoneOrder objectAtIndex:j] intValue] == 1) {
                        [zoneOrder removeObjectAtIndex:j];
                        j = 100;
                    }
                    j++;
                }
            }
            else {
                [zoneOrder removeObjectAtIndex:0];
            }

            if (zoneUsed == 0) {
                if (threatValue == 1) {
                    [threatName appendString:[self eventText:@"Internal threat"]];
                    [threatSound appendString:@",internal_threat"];
                }
                else {
                    [threatName appendString:[self eventText:@"Serious internal threat"]];
                    [threatSound appendString:@",serious_internal_threat"];
                }
            }
            else {

                if (threatValue == 1) {
                    [threatName appendString:[self eventText:@"Threat "]];
                    [threatSound appendString:@",threat"];
                }
                else {
                    [threatName appendString:[self eventText:@"Serious threat "]];
                    [threatSound appendString:@",serious_threat"];
                }
                [threatName appendString:[self eventText:@"zone "]];
                if (zoneUsed == 1) {
                    [threatName appendString:[self eventText:@"white"]];
                    [threatName appendString:[self eventText:@"white zone"]];
                    [threatSound appendString:@",zone_white"];
                }
                else if (zoneUsed == 2) {
                    [threatName appendString:[self eventText:@"red"]];
                    [threatName appendString:[self eventText:@"red zone"]];
                    [threatSound appendString:@",zone_red"];
                }
                else if (zoneUsed == 3) {
                    [threatName appendString:[self eventText:@"blue"]];
                    [threatName appendString:[self eventText:@"blue zone"]];
                    [threatSound appendString:@",zone_blue"];
                }
            }
            [self setMissionEvent:timeOfThreat eventString:threatName sound:[NSString stringWithFormat:@"alert,%@,repeat,%@", threatSound, threatSound]];

            [threats replaceObjectAtIndex:i withObject:threatName];
            [threatSounds replaceObjectAtIndex:i withObject:threatSound];
        }
    }

    int numberOfIncomingDatas = (int)savedUserValues.incomingData;
    if (numberOfIncomingDatas > 0) {
        [self setMissionEventBetween:30 andTime:beginSecondPhase eventString:@"Incoming data" sound:@"incoming_data"];
    }
    if (numberOfIncomingDatas > 1) {
        [self setMissionEventBetween:30 andTime:beginSecondPhase eventString:@"Incoming data" sound:@"incoming_data"];
    }
    if (numberOfIncomingDatas > 2) {
        [self setMissionEventBetween:beginSecondPhase andTime:beginThirdPhase eventString:@"Incoming data" sound:@"incoming_data"];
    }
    if (numberOfIncomingDatas > 3) {
        [self setMissionEventBetween:beginSecondPhase andTime:beginThirdPhase eventString:@"Incoming data" sound:@"incoming_data"];
    }
    if (numberOfIncomingDatas > 4) {
        [self setMissionEventBetween:beginThirdPhase andTime:missionEnd eventString:@"Incoming data" sound:@"incoming_data"];
    }

    int numberOfDataTransfers = (int)savedUserValues.dataTransfer;
    if (numberOfDataTransfers > 0) {
        [self setDataTransferBetween:beginSecondPhase andTime:beginThirdPhase];
    }
    if (numberOfDataTransfers > 1) {
        [self setDataTransferBetween:24000 andTime:(beginSecondPhase + 24000)];
    }
    if (numberOfDataTransfers > 2) {
        [self setDataTransferBetween:12000 andTime:(beginSecondPhase + 12000)];
    }
    if (numberOfDataTransfers > 3) {
        [self setDataTransferBetween:beginThirdPhase andTime:missionEnd];
    }
    if (numberOfDataTransfers > 4) {
        [self setDataTransferBetween:beginThirdPhase andTime:missionEnd];
    }
    if (numberOfDataTransfers > 5) {
        [self setDataTransferBetween:beginSecondPhase andTime:beginThirdPhase];
    }
    if (numberOfDataTransfers > 6) {
        [self setDataTransferBetween:12000 andTime:(beginSecondPhase + 24000)];
    }
    if (numberOfDataTransfers > 7) {
        [self setDataTransferBetween:12000 andTime:beginThirdPhase];
    }
    if (numberOfDataTransfers > 8) {
        [self setDataTransferBetween:beginSecondPhase andTime:beginThirdPhase];
    }
    if (numberOfDataTransfers > 9) {
        [self setDataTransferBetween:12000 andTime:missionEnd];
    }

    int numberOfMillisecondsOfCommunicationShutdown = (int)savedUserValues.communicationsDown * 100;
    AVAudioPlayer *communicationsDownSound = [self soundPlayer:@"communications_down"];
    AVAudioPlayer *communicationsBackSound = [self soundPlayer:@"communications_restored"];
    int communicationsDownDuration = [communicationsDownSound duration] * 100;
    int communicationsBackDuration = [communicationsBackSound duration] * 100;

    while (numberOfMillisecondsOfCommunicationShutdown > 200) {
        int lengthOfThisCommunicationShutdown = arc4random() % 600 + arc4random() % 600 + 200;
        if (numberOfMillisecondsOfCommunicationShutdown < lengthOfThisCommunicationShutdown) {
            lengthOfThisCommunicationShutdown = numberOfMillisecondsOfCommunicationShutdown;
            numberOfMillisecondsOfCommunicationShutdown = 0;
        }
        else {
            numberOfMillisecondsOfCommunicationShutdown -= lengthOfThisCommunicationShutdown;
        }
        int startOfCommunicationsDown = [self startTimeForEventBetween:6000 andTime:missionEnd
                                                              duration:(communicationsDownDuration + lengthOfThisCommunicationShutdown + communicationsBackDuration)
                                         ];
        if (startOfCommunicationsDown > 0) {
            int endOfCommunicationsDown = startOfCommunicationsDown;

            [self setMissionEvent:endOfCommunicationsDown eventString:@"Communications system down" sound:@"communications_down"];
            [usedTimeRanges removeLastObject];
            endOfCommunicationsDown += communicationsDownDuration + 10;

            [self setMissionEvent:endOfCommunicationsDown sound:@"white_noise"];
            AVAudioPlayer *whiteNoise = [missionSounds objectForKey:[NSString stringWithFormat:@"%d", endOfCommunicationsDown]];
            if (whiteNoise) {
                whiteNoise.numberOfLoops = -1;
            }
            [usedTimeRanges removeLastObject];
            endOfCommunicationsDown += lengthOfThisCommunicationShutdown;

            [self setMissionEvent:endOfCommunicationsDown eventString:@"Communications restored" sound:@"communications_restored"];
            [usedTimeRanges removeLastObject];
            endOfCommunicationsDown += communicationsBackDuration + 10;

            [usedTimeRanges addObject:[NSArray arrayWithObjects:[NSNumber numberWithInt:startOfCommunicationsDown], [NSNumber numberWithInt:endOfCommunicationsDown], nil]];
        }
    }

    NSEnumerator *enumerator = [usedTimeRanges objectEnumerator];
    NSArray *thisRange;
    while ((thisRange = [enumerator nextObject])) {
        int rangeEnd = [[thisRange objectAtIndex:1] intValue];
        if (![missionSounds valueForKey:[NSString stringWithFormat:@"%d", rangeEnd]] && rangeEnd < missionEnd) {
            if (rangeEnd < beginSecondPhase) {
                [self setMissionEvent:rangeEnd sound:@"red_alert_1"];
            }
            else if (rangeEnd < beginThirdPhase) {
                [self setMissionEvent:rangeEnd sound:@"red_alert_2"];
            }
            else {
                [self setMissionEvent:rangeEnd sound:@"red_alert_3"];
            }
            AVAudioPlayer *backgoundSound = [missionSounds objectForKey:[NSString stringWithFormat:@"%d", rangeEnd]];
            if (backgoundSound) {
                backgoundSound.volume = (0.2 + (0.7 * ([[NSNumber numberWithInt:rangeEnd] floatValue] / [[NSNumber numberWithInt:missionEnd] floatValue])));
                backgoundSound.numberOfLoops = -1;
            }
        }
    }

    if ([savedUserValues.programStatus isEqualToString:@"preparing"]) {
        // Was not aborted.
        [self runTimer];
    }
}

// -----------------

- (void)setMissionEvent:(int)time eventString:(NSString *)eventName {
    [self setMissionEvent:time eventString:eventName sound:@""];
}

- (void)setMissionEvent:(int)time sound:(NSString *)soundName {
    [self setMissionEvent:time eventString:@"" sound:soundName];
}

- (void)setMissionEvent:(int)time eventString:(NSString *)eventName sound:(NSString *)soundName {
    if (eventName && [eventName length] > 0) {
        [missionData setValue:[self eventText:eventName] forKey:[NSString stringWithFormat:@"%d", time]];
    }
    if (soundName && [soundName length] > 0) {

        NSArray *listOfSounds = [soundName componentsSeparatedByString:@","];
        NSEnumerator *enumerator = [listOfSounds objectEnumerator];
        NSString *thisSound;
        int beginTime = time;
        while ((thisSound = [enumerator nextObject])) {

            AVAudioPlayer *actualSound = [self soundPlayer:thisSound];
            if (actualSound) {
                if ([soundName isEqualToString:@"white_noise"]) {
                    // My white noise is too damn loud.
                    actualSound.volume = 0.4;
                }
                [missionSounds setValue:actualSound forKey:[NSString stringWithFormat:@"%d", time]];
                time += ([actualSound duration]*100) + 10;
            }
        }
        if (beginTime != time && ([soundName rangeOfString:@"red_alert"].location == NSNotFound)) {
            [usedTimeRanges addObject:[NSArray arrayWithObjects:[NSNumber numberWithInt:beginTime], [NSNumber numberWithInt:time], nil]];
        }
    }
}

- (int)setMissionEventBetween:(int)startTime andTime:(int)endTime eventString:(NSString *)eventName sound:(NSString *)soundName {
    AVAudioPlayer *neededSound = [self soundPlayer:soundName];
    int eventDuration = ([neededSound duration]*100);

    int eventTime = [self startTimeForEventBetween:startTime andTime:endTime duration:eventDuration];
    if (eventTime > 0) {
        [self setMissionEvent:eventTime eventString:eventName sound:soundName];
    }
    return eventTime;
}

- (void)setDataTransferBetween:(int)startTime andTime:(int)endTime {
    int timeFound = [self setMissionEventBetween:startTime andTime:endTime eventString:@"Data transfer" sound:@"data_transfer"];
    if (timeFound > 0) {
        [self setMissionEvent:(timeFound + 1000) eventString:@"Data transfer complete"];
    }
}

- (int)startTimeForEventBetween:(int)startTime andTime:(int)endTime duration:(int)eventDuration {
    int tries = 0;
    int eventTime;
    Boolean redo = YES;
    while (redo) {
        redo = NO;
        eventTime = startTime + arc4random() % (endTime - eventDuration - startTime);
        int eventEndTime = eventTime + eventDuration;
        NSEnumerator *enumerator = [usedTimeRanges objectEnumerator];
        NSArray *thisRange;
        while ((thisRange = [enumerator nextObject])) {
            int rangeStart = [[thisRange objectAtIndex:0] intValue];
            int rangeEnd = [[thisRange objectAtIndex:1] intValue];
            if (eventEndTime >= rangeStart && eventTime <= rangeEnd) {
                redo = YES;
                if (tries++ > 20) {
                    // Give up.
                    return -1;
                }
                break;
            }
        }
    }
    return eventTime;
}

- (AVAudioPlayer *)soundPlayer:(NSString *)fileName {
    AVAudioPlayer *actualSound = NULL;
    if (soundPath) {
        NSString *soundFilePath = [[NSBundle mainBundle] pathForResource:fileName ofType:@"mp3" inDirectory:soundPath];
        if (!soundFilePath) {
            soundFilePath = [[NSBundle mainBundle] pathForResource:fileName ofType:@"mp3" inDirectory:@"English -- Simone"];
        }
        if (soundFilePath) {
            NSURL *soundFile = [NSURL fileURLWithPath:soundFilePath];
            if (soundFile) {
                NSError *error;
                actualSound = [[[AVAudioPlayer alloc] initWithContentsOfURL:soundFile error:&error] autorelease];
                if (actualSound == nil) {
                    NSLog(@"Bad sound file: %@", [error description]);
                }
                else {
                    [actualSound prepareToPlay];
                }
            }
        }
    }
    return actualSound;
}

// -----------------

- (void)runTimer {

    [UIApplication sharedApplication].idleTimerDisabled = YES;

    UserValues *savedUserValues = [UserValues sharedValues];

    savedUserValues.programStatus = @"playing";

    UITabBarItem *firstTab = [savedUserValues.mainTabBar.items objectAtIndex:0];
    [firstTab setTitle:@"Abort"];

    UITabBarItem *thirdTab = [savedUserValues.mainTabBar.items objectAtIndex:2];
    [thirdTab setTitle:@"Pause"];
    [thirdTab setImage:[UIImage imageNamed:@"Pause.png"]];

    if (timerIsRunning) {
        [missionTimer invalidate];
    }

    timerIsRunning = YES;

    // Change scheduledTimerWithTimeInterval:0.01 to lower number to run faster for testing.

    missionTimer = [NSTimer
                    scheduledTimerWithTimeInterval:0.01
                    target:self
                    selector:@selector(updateTimer)
                    userInfo:nil
                    repeats:YES
                    ];
}

- (void)updateTimer {

    NSString *currentTime = [NSString stringWithFormat:@"%ld", (long)missionMilliSeconds];

    NSString *currentData = [missionData valueForKey:currentTime];
    if (currentData.length) {
        [self addEvent:currentData];
        // Remove no longer needed item to save memory.
        [missionData removeObjectForKey:currentTime];
    }

    AVAudioPlayer *nextSound = [missionSounds valueForKey:currentTime];
    if (nextSound) {
        if (currentSound && currentSound.playing) {
            [currentSound stop];
        }
        self.currentSound = nextSound;
        [currentSound play];

        // Remove no longer needed item to save memory.
        [missionSounds removeObjectForKey:currentTime];
    }

    if ((missionMilliSeconds % 100) == 0) {
        self.timerLabel.text = [self timerString];
    }
    missionMilliSeconds++;

    if ([currentData isEqualToString:[self eventText:@"Begin third phase"]]) {
        [self performSelector:@selector(hyperspaceButton) withObject:nil afterDelay:0.1];
    }

    if ([currentData isEqualToString:[self eventText:@"Operation has ended"]]) {
        [missionTimer invalidate];
        timerIsRunning = NO;
        [self hideAllMultiButtons];
        [self performSelector:@selector(walkThrough) withObject:nil afterDelay:10.0];
        UserValues *savedUserValues = [UserValues sharedValues];
        savedUserValues.programStatus = @"finishing";
    }
}

- (NSString *)timerString {
    NSString *newText = [NSString stringWithFormat:@"%d:%02ld", (int)(missionMilliSeconds / 6000), (long)((missionMilliSeconds / 100) % 60)];
    return newText;
}

- (void)addEvent:(NSString *)newEvent {
    [pastMissionData addObject:[NSString stringWithFormat:@"%@ %@", [self timerString], newEvent]];
    self.eventLabel.text = newEvent;
    [self scrollTableView];
}

- (void)scrollTableView {
    [self.tableView reloadData];
    if ([pastMissionData count] > 0) {
        NSIndexPath *scrollIndexPath = [NSIndexPath indexPathForRow:([pastMissionData count] - 1) inSection:0];
        [self.tableView scrollToRowAtIndexPath:scrollIndexPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
    }
}

// -----------------

- (void)viewWillDisappear:(BOOL)animated{
    [self pauseMission];
    [super viewWillDisappear:animated];
}

- (void)pauseMission {
    if (currentSound && currentSound.playing) {
        [currentSound pause];
    }
    if (timerIsRunning) {
        [missionTimer invalidate];
        timerIsRunning = NO;
    }
    UserValues *savedUserValues = [UserValues sharedValues];
    if ([savedUserValues.programStatus isEqualToString:@"playing"]) {
        savedUserValues.programStatus = @"pausing";
        [self changeMiddleButtonToPlay];
        self.pausedLabel.hidden = NO;
    }
}

- (void)resumeMission {
    UserValues *savedUserValues = [UserValues sharedValues];
    if ([savedUserValues.programStatus isEqualToString:@"pausing"]) {
        if (currentSound) {
            [currentSound play];
        }
        [self runTimer];
    }
    self.pausedLabel.hidden = YES;
}

- (void)abortMission {
    [self pauseMission];
    [self changeToSetupMode];
    if (currentSound) {
        [currentSound stop];
    }

    [self resetVariables];
}

// -----------------

- (void)runQueuedSounds {
    if ([queuedSounds count] > 0) {
        AVAudioPlayer *firstSound = [queuedSounds objectAtIndex:0];
        if (!firstSound.playing) {
            if (currentSound == firstSound) {
                [queuedSounds removeObjectAtIndex:0];
                if ([queuedSounds count] == 0) {
                    return;
                }
                firstSound = [queuedSounds objectAtIndex:0];
            }
            self.currentSound = firstSound;
            [currentSound play];
        }
    }
}

- (void)queueSound:(NSString *)soundName {
    NSArray *listOfSounds = [soundName componentsSeparatedByString:@","];
    NSEnumerator *enumerator = [listOfSounds objectEnumerator];
    NSString *thisSound;
    while ((thisSound = [enumerator nextObject])) {
        AVAudioPlayer *newSound = [self soundPlayer:thisSound];
        if (newSound ) {
            [queuedSounds addObject:newSound];
        }
    }
}

- (void)queueTurnSound:(int)turn {
    [self queueSound:[NSString stringWithFormat:@"time_t_plus_%d", turn]];
}

- (void)changeToSetupMode {
    self.pausedLabel.hidden = YES;
    UserValues *savedUserValues = [UserValues sharedValues];
    if (![savedUserValues.programStatus isEqualToString:@"pausing"]) {
        if (missionTimer != nil) {
          [missionTimer invalidate];
        }
        timerIsRunning = NO;
    }
    if (multiButtons) {
        [self hideAllMultiButtons];
    }
    savedUserValues.programStatus = @"setup";
    [self changeMiddleButtonToPlay];
}

- (void)changeMiddleButtonToPlay {
    UserValues *savedUserValues = [UserValues sharedValues];
    UITabBarItem *firstTab = [savedUserValues.mainTabBar.items objectAtIndex:0];
    [firstTab setTitle:@"Setup"];
    UITabBarItem *thirdTab = [savedUserValues.mainTabBar.items objectAtIndex:2];
    [thirdTab setTitle:@"Play"];
    [thirdTab setImage:[UIImage imageNamed:@"Triangle-Right.png"]];
}

// -----------------

- (void)walkThrough {

    UserValues *savedUserValues = [UserValues sharedValues];

    if (![savedUserValues.programStatus isEqualToString:@"finishing"]) {
        return;
    }
    savedUserValues.programStatus = @"walking";

    NSString *soundCheck = [[NSBundle mainBundle] pathForResource:@"reset_ship" ofType:@"mp3" inDirectory:soundPath];
    if (!soundCheck) {
        if ([soundPath rangeOfString:@"German"].location != NSNotFound) {
            soundPath = @"German -- Claudia";
        }
        else if ([soundPath rangeOfString:@"Spanish"].location != NSNotFound) {
            soundPath = @"Spanish -- Juanlu";
        }
        else if ([soundPath rangeOfString:@"Czech"].location != NSNotFound) {
            soundPath = @"Czech -- Ales";
        }
        else {
            soundPath = @"English -- Simone";
        }
    }

    timerIsRunning = YES;
    missionTimer = [NSTimer
                    scheduledTimerWithTimeInterval:0.1
                    target:self
                    selector:@selector(runQueuedSounds)
                    userInfo:nil
                    repeats:YES
                    ];

    currentStep = 0;
    [self addMessageNoScrollYet:@""];
    [self addMessageNoScrollYet:@"Reset the ship"];
    [self queueSound:@"reset_ship"];

    UITabBarItem *thirdTab = [savedUserValues.mainTabBar.items objectAtIndex:2];
    [thirdTab setTitle:@"Step"];
    [thirdTab setImage:[UIImage imageNamed:@"Checkmark.png"]];

    if (existingThreats) {
        [existingThreats removeAllObjects];
    }
    else {
        existingThreats = [[[NSMutableArray alloc] initWithCapacity:8] retain];
    }
    if (existingRockets) {
        [existingRockets removeAllObjects];
    }
    else {
        existingRockets = [[[NSMutableArray alloc] initWithCapacity:3] retain];
    }
    if (visualPoints) {
        [visualPoints removeAllObjects];
    }
    else {
        visualPoints = [[[NSMutableArray alloc] initWithCapacity:3] retain];
    }
    earlyHyperspace = NO;

    for (int i=0; i < 3; i++) {
        [visualPoints addObject:[NSNumber numberWithInt:0]];
    }

    currentStep = 10;
    delayOnTurn = 3;
    rocketsLeft = 3;

    [self nextStep];
}

- (void)nextStep {
    int turn = (int)(currentStep / 10);
    [self hideAllMultiButtons];

    if (turn > (shortMission ? 8 : 13)) {
        return;
    }

    if ((turn == 11 || turn == 12) && earlyHyperspace) {
        [self addMessage:@"Early jump to hyperspace"];
        turn = 13;
        currentStep = 130;
    }

    if ((currentStep % 10) == 0) {
        currentStep++;
        // Threat step.
        if (turn <= 8 && [threats objectAtIndex:(turn - 1)]) {
            NSObject *currentThreat = [threats objectAtIndex:(turn - 1)];
            if (currentThreat && [currentThreat isKindOfClass:[NSString class]]) {
                [existingThreats addObject:(NSString *)currentThreat];
                [self addMessage:[(NSString *)currentThreat substringFromIndex:4]];
                [self queueSound:[threatSounds objectAtIndex:(turn - 1)]];
            }
        }
    }

    if ((currentStep % 10) == 1) {
        currentStep++;
        if (turn == delayOnTurn) {
            [self addMessageNoScrollYet:@"Crew delayed"];
            [self queueTurnSound:turn];
            [self queueSound:@"crew_delayed"];
        }
        else if (turn <= (shortMission ? 7 : 12)) {
            [self addMessage:@"Perform crew actions"];
            [self queueTurnSound:turn];
            [self queueSound:@"perform_crew_actions"];
            [self showMultiButton:@"Visual Confirmation"];
            if (turn == 10 || turn == 11) {
                [self showMultiButton:@"Early Hyperspace"];
            }
            NSString *currentThreat;
            NSEnumerator *threatEnumerator = [existingThreats objectEnumerator];
            while ((currentThreat = [threatEnumerator nextObject])) {
                if ([currentThreat rangeOfString:[self eventText:@"nternal"]].location != NSNotFound) {
                    [self showMultiButton:[NSString stringWithFormat:@"%@ %@ %@", [currentThreat substringToIndex:3], [self eventText:@"threat"], [self eventText:@"destroyed"]]];
                }
            }
            if (rocketsLeft > 0) {
                [self showMultiButton:@"Launched rocket"];
            }
            if (turn == 1 || (turn == 2 && delayOnTurn == 3) || turn == 4 || (turn == 5 && delayOnTurn == 6) || turn == 8 || (turn == 9 && delayOnTurn == 10)) {
                [self showMultiButton:@"Checked computer"];
            }
            return;
        }
    }

    if ((currentStep % 10) == 2) {
        currentStep++;

        Boolean rocketDamage = NO;
        if ([existingRockets count] && [[existingRockets objectAtIndex:0] intValue] <= turn) {
            [existingRockets removeObjectAtIndex:0];
            rocketDamage = YES;
        }

        Boolean externalThreats = NO;
        NSString *currentThreat;
        NSEnumerator *threatEnumerator = [existingThreats objectEnumerator];
        while ((currentThreat = [threatEnumerator nextObject])) {
            if ([currentThreat rangeOfString:[self eventText:@"nternal"]].location == NSNotFound) {
                if (turn != delayOnTurn || rocketDamage) {
                    [self showMultiButton:[NSString stringWithFormat:@"%@ %@ %@", [currentThreat substringToIndex:3], [self eventText:@"threat"], [self eventText:@"destroyed"]]];
                }
                externalThreats = YES;
            }
        }
        if (externalThreats) {
            if (rocketDamage) {
                if (turn == (shortMission ? 8 : 13)) {
                    [self addMessage:@"Resolve last rocket"];
                    [self queueSound:@"resolve_rocket"];
                }
                else {
                    if (turn == delayOnTurn) {
                        [self addMessage:@"Resolve rocket"];
                        [self queueSound:@"resolve_rocket"];
                    }
                    else {
                        [self addMessage:@"Resolve rocket and laser fire"];
                        [self queueSound:@"resolve_rocket_and_laser"];
                    }
                }
                return;
            }
            else if (turn <= (shortMission ? 7 : 12) && turn != delayOnTurn) {
                [self addMessage:@"Resolve laser fire"];
                [self queueSound:@"resolve_laser_fire"];
                return;
            }
        }
        else if (rocketDamage) {
            [self addMessage:@"Rocket hits nothing"];
            [self queueSound:@"rocket_launch"];
            return;
        }
    }

    if ((currentStep % 10) == 3) {
        currentStep++;
        Boolean threatsExist = NO;
        NSString *currentThreat;
        NSEnumerator *threatEnumerator = [existingThreats objectEnumerator];
        while ((currentThreat = [threatEnumerator nextObject])) {
            int threatFrom = ([currentThreat characterAtIndex:2] - 48);
            [self addMessageNoScrollYet:[NSString stringWithFormat:@"%@ T+%d %@", [self eventText:@"Threat from"], threatFrom, [self eventText:@"advances"]]];
            if (!threatsExist) {
                [self queueSound:@"threat_from"];
            }
            [self queueTurnSound:threatFrom];
            [self showMultiButton:[NSString stringWithFormat:@"T+%d %@ %@", threatFrom, [self eventText:@"threat"], [self eventText:@"survived"]]];
            threatsExist = YES;
        }
        if (threatsExist) {
            [self queueSound:@"advances"];
            [self showMultiButton:@"Ship destroyed"];
            [self scrollTableView];
            return;
        }
    }

    if ((currentStep % 10) == 4) {
        currentStep++;
        if ([existingRockets count] && turn < (shortMission ? 8 : 13)) {
            [self addMessage:@"Move rocket"];
            [self queueSound:@"move_rocket"];
            return;
        }
    }

    if ((currentStep % 10) == 5) {
        currentStep++;
        if (turn == 2 || turn == 5 || turn == 9) {
            if (delayOnTurn == turn + 1) {
                [self addMessage:[NSString stringWithFormat:@"%@ T+%ld", [self eventText:@"Computer not checked, delayed"], (long)delayOnTurn]];
                [self queueSound:@"computer_not_checked_crew_delayed"];
            }
            else {
                [self addMessageNoScrollYet:@"Computer was checked"];
            }
        }
        else if (turn == 3) {
            delayOnTurn = 6;
        }
        else if (turn == 7) {
            delayOnTurn = 10;
        }
    }

    if (turn >= (shortMission ? 8 : 13)) {
        // All done.
        currentStep = 0;
        [self addMessageNoScrollYet:@"Returned to base safely"];
        [self addMessageNoScrollYet:@""];
        [self addMessageNoScrollYet:@"Score: sum value of threats"];
        [self addMessageNoScrollYet:@"   subtract knocked out players times two,"];
        [self addMessageNoScrollYet:@"   subtract disabled battlebots,"];
        [self addMessageNoScrollYet:@"   subtract number of damage markers,"];
        [self addMessageNoScrollYet:@"   counting the worst zone twice"];
        int visualPointsTotal = 0;
        for (int i = 0; i < 3; i++) {
            visualPointsTotal += [[visualPoints objectAtIndex:i] intValue];
        }
        if (visualPointsTotal) {
            [self addMessageNoScrollYet:[NSString stringWithFormat:@"   %@ %d %@", [self eventText:@"add"], visualPointsTotal, [self eventText:@"for visual confirmation"]]];
        }

        [self addMessageNoScrollYet:@""];
        [self addMessageNoScrollYet:@"Experience: 1/10 of score, round down"];
        if (![[self eventText:@"Experience: line 2"] isEqualToString:@"Experience: line 2"]) {
            [self addMessageNoScrollYet:@"Experience: line 2"];
        }
        UserValues *savedUserValues = [UserValues sharedValues];
        int difficultyBonus = (int)savedUserValues.difficultyBonus;
        if (difficultyBonus) {
            [self addMessageNoScrollYet:[NSString stringWithFormat:@"   %@ %d %@", [self eventText:@"plus"], difficultyBonus, [self eventText:@"for mission difficulty"]]];
        }
        [self addMessage:@""];
        [self queueSound:@"early_hyperspace"];
        currentStep = 10000;
        [self performSelector:@selector(changeToSetupMode) withObject:nil afterDelay:10.0];
        return;
    }
    currentStep = (turn + 1) * 10;

    [self nextStep];
    return;
}

- (void)addMessageNoScrollYet:(NSString *)message {
    int turn = (int)(currentStep / 10);

    message = [self eventText:message];
    self.eventLabel.text = message;

    if (turn == 0 || turn > (shortMission ? 8 : 13)) {
        self.timerLabel.text = @"";
        [pastMissionData addObject:message];
    }
    else {
        self.timerLabel.text = [NSString stringWithFormat:@"T+%d", turn];
        [pastMissionData addObject:[NSString stringWithFormat:@"T+%d %@", turn, message]];
    }
}

- (void)addMessage:(NSString *)message {
    [self addMessageNoScrollYet:message];
    [self scrollTableView];
}

- (void)hideAllMultiButtons {
    UIButton *currentButton;

    if (!multiButtons) {
        multiButtons = [[NSArray arrayWithObjects:button0, button1, button2, button3, button4, button5, button6, button7, button8, button9, nil] retain];
    }

    NSEnumerator *multiButtonEnumerator = [multiButtons objectEnumerator];
    while ((currentButton = [multiButtonEnumerator nextObject])) {
        currentButton.hidden = YES;
    }
    multiButtonFree = 0;
}

- (void)showMultiButton:(NSString *)action {
    int currentButtonNumber = (int)multiButtonFree;
    if (currentButtonNumber < 10) {
        UIButton *currentButton = [multiButtons objectAtIndex:currentButtonNumber];
        currentButton.hidden = NO;
        [currentButton setBackgroundImage:[UIImage imageNamed:@"ButtonBackground.png"] forState:UIControlStateNormal];
        [currentButton setTitle:[self eventText:action] forState:UIControlStateNormal];
        currentButton.titleLabel.font = [UIFont systemFontOfSize:15];
        currentButton.titleLabel.adjustsFontSizeToFitWidth = YES;
        multiButtonFree++;
    }
    else {
        NSLog(@"Not enough buttons for %@", action);
    }
}

- (void)hyperspaceButton {
    [self hideAllMultiButtons];
    [self showMultiButton:@"Hyperspace"];
}

- (void)buttonPressed:(id)sender {

    UIButton *buttonUsed = (UIButton *)sender;
    buttonUsed.hidden = YES;
    int turn = (int)(currentStep / 10);

    NSString *action = buttonUsed.currentTitle;
    if ([action isEqualToString:[self eventText:@"Hyperspace"]]) {
        // This action happens during a mission.
        [self setMissionEvent:(int)missionMilliSeconds eventString:@"Operation has ended" sound:@"early_hyperspace"];
    }
    else if ([action rangeOfString:[self eventText:@"threat"]].location != NSNotFound) {
        NSString *threatNumber = [action substringWithRange:NSMakeRange(2, 1)];
        NSString *threatResult = [action substringFromIndex:([self eventText:@"threat"].length + 5)];
        for (int i = 0; i < [existingThreats count]; i++) {
            if ([[[existingThreats objectAtIndex:i] substringWithRange:NSMakeRange(2, 1)] isEqualToString:threatNumber]) {
                [existingThreats removeObjectAtIndex:i];
                i = 100;
            }
        }
        [self addMessage:[NSString stringWithFormat:@"%@ T+%@ %@", [self eventText:@"Threat from"], threatNumber, threatResult]];
        NSString *currentThreat = (NSString *)[threatSounds objectAtIndex:([threatNumber intValue] - 1)];

        if ([currentThreat rangeOfString:@"internal"].location != NSNotFound) {
            if ([threatResult isEqualToString:[self eventText:@"destroyed"]]) {
                [self queueSound:@"internal_kill"];
            }
            else {
                [self queueSound:@"internal_survives"];
            }
        }
        else {
            if ([threatResult isEqualToString:[self eventText:@"destroyed"]]) {
                [self queueSound:@"external_kill"];
            }
            else {
                [self queueSound:@"external_survives"];
            }
        }
    }
    else if ([action isEqualToString:[self eventText:@"Launched rocket"]]) {
        [existingRockets addObject:[NSNumber numberWithInt:(turn + 1)]];
        [self addMessage:[NSString stringWithFormat:@"%@ T+%d", [self eventText:@"Rocket launched, will strike"], (turn + 1)]];
        [self queueSound:@"rocket_launch"];
        rocketsLeft--;
    }
    else if ([action isEqualToString:[self eventText:@"Checked computer"]]) {
        if (turn == 1 || turn == 2) {
            delayOnTurn = 6;
        }
        else if (turn == 4 || turn == 5) {
            delayOnTurn = 10;
        }
        else {
            delayOnTurn = -1;
        }
        [self addMessage:@"Computer checked"];
        [self queueSound:@"computer_checked"];
    }
    else if ([action isEqualToString:[self eventText:@"Ship destroyed"]]) {
        [self hideAllMultiButtons];
        currentStep = 10000;
        [self addMessageNoScrollYet:@""];
        [self addMessageNoScrollYet:@"Ship destroyed"];
        [self addMessage:@""];
        [self queueSound:@"ship_destroyed"];
        [self performSelector:@selector(changeToSetupMode) withObject:nil afterDelay:15.0];
    }
    else if ([action isEqualToString:[self eventText:@"Early Hyperspace"]]) {
        earlyHyperspace = YES;
        [self addMessage:@"Ship will jump early"];
    }
    else if ([action isEqualToString:[self eventText:@"Visual Confirmation"]]) {
        int i;
        for (i=1; i <= 7; i++) {
            [self showMultiButton:[NSString stringWithFormat:@"%@: %d %@", [self eventText:@"Visual"], i, [self eventText:@"crew"]]];
        }
    }
    else if ([action rangeOfString:[self eventText:@"Visual"]].location != NSNotFound) {
        int crewNumber = [[action substringFromIndex:[[self eventText:@"Visual"] length] + 2] intValue];
        int pointsForVisualConfirmation = crewNumber;
        if (crewNumber > 3) {
            pointsForVisualConfirmation += (crewNumber - 3);
        }
        int phase = 0;
        if (turn >= 4) {
            phase = 1;
        }
        if (turn >= 8) {
            phase = 2;
        }
        int previousPointsForVisual = [[visualPoints objectAtIndex:phase] intValue];
        if (pointsForVisualConfirmation > previousPointsForVisual) {
            [visualPoints replaceObjectAtIndex:phase withObject:[NSNumber numberWithInt:pointsForVisualConfirmation]];
            [self addMessage:[NSString stringWithFormat:@"%@, %d %@", [self eventText:@"Visual confirmation"], pointsForVisualConfirmation, [self eventText:@"points"]]];
        }
        else {
            [self addMessage:@"Visual confirmation, no extra points"];
        }
        UIButton *currentButton;
        NSEnumerator *multiButtonEnumerator = [multiButtons objectEnumerator];
        while ((currentButton = [multiButtonEnumerator nextObject])) {
            if ([currentButton.titleLabel.text rangeOfString:[self eventText:@"Visual"]].location != NSNotFound) {
                currentButton.hidden = YES;
            }
        }
        if (crewNumber == 1) {
            [self queueSound:@"observe_single"];
        }
        else {
            [self queueSound:@"observe_multiple"];
        }
    }
    else {
        NSLog(@"Unknown multi button: %@", action);
    }
}

- (void)loadEventTexts {
    if (eventTexts) {
        [eventTexts removeAllObjects];
    }
    else {
        eventTexts = [[[NSMutableDictionary alloc] initWithCapacity:50] retain];
    }

    UserValues *savedUserValues = [UserValues sharedValues];
    soundPath = savedUserValues.soundDirectory;

    [eventTexts setObject:@"" forKey:@"red zone"];
    [eventTexts setObject:@"" forKey:@"blue zone"];
    [eventTexts setObject:@"" forKey:@"white zone"];

    if ([soundPath rangeOfString:@"French"].location != NSNotFound) {
        [eventTexts setObject:@"" forKey:@""];
        [eventTexts setObject:@"préparation de la mission" forKey:@"preparing mission"];
        [eventTexts setObject:@"Commencez la première phase" forKey:@"Begin first phase"];
        [eventTexts setObject:@"Première phase termine dans 1 minute" forKey:@"First phase ends in 1 minute"];
        [eventTexts setObject:@"Première phase termine dans 20 sec." forKey:@"First phase ends in 20 seconds"];
        [eventTexts setObject:@"Première phase termine dans 7 sec." forKey:@"First phase ends in 7 seconds"];
        [eventTexts setObject:@"Début de la seconde phase" forKey:@"Begin second phase"];
        [eventTexts setObject:@"Seconde phase termine dans 1 minute" forKey:@"Second phase ends in 1 minute"];
        [eventTexts setObject:@"Seconde phase termine dans 20 sec." forKey:@"Second phase ends in 20 seconds"];
        [eventTexts setObject:@"Seconde phase termine dans 7 sec." forKey:@"Second phase ends in 7 seconds"];
        [eventTexts setObject:@"Début de la troisième phase" forKey:@"Begin third phase"];
        [eventTexts setObject:@"Les opérations terminent dans 1 minute" forKey:@"Operation ends in 1 minute"];
        [eventTexts setObject:@"Les opérations terminent dans 20 sec." forKey:@"Operation ends in 20 seconds"];
        [eventTexts setObject:@"Les opérations terminent dans 7 sec." forKey:@"Operation ends in 7 seconds"];
        [eventTexts setObject:@"Mission terminée" forKey:@"Operation has ended"];
        [eventTexts setObject:@"Données entrantes" forKey:@"Incoming data"];
        [eventTexts setObject:@"Système de communication en panne" forKey:@"Communications system down"];
        [eventTexts setObject:@"Communications rétablies" forKey:@"Communications restored"];
        [eventTexts setObject:@"Transfert de données" forKey:@"Data transfer"];
        [eventTexts setObject:@"Transfert de données terminé" forKey:@"Data transfer complete"];
        [eventTexts setObject:@"Réinitialiser le vaisseau" forKey:@"Reset the ship"];
        [eventTexts setObject:@"Début du saut en hyperespace" forKey:@"Early jump to hyperspace"];
        [eventTexts setObject:@"Exécuter les actions de l’équipage" forKey:@"Perform crew actions"];
        [eventTexts setObject:@"Résoudre tir roquette final" forKey:@"Resolve last rocket"];
        [eventTexts setObject:@"Résoudre les tirs roquettes" forKey:@"Resolve rocket"];
        [eventTexts setObject:@"Résoudre les tirs roquettes et les tirs laser" forKey:@"Resolve rocket and laser fire"];
        [eventTexts setObject:@"Résoudre les tirs laser" forKey:@"Resolve laser fire"];
        [eventTexts setObject:@"Cible roquette ratée" forKey:@"Rocket hits nothing"];
        [eventTexts setObject:@"Déplacer les roquettes" forKey:@"Move rocket"];
        [eventTexts setObject:@"Ordinateur vérifié" forKey:@"Computer checked"];
        [eventTexts setObject:@"Saut du vaisseau avancé" forKey:@"Ship will jump early"];
        [eventTexts setObject:@"Confirmation visuelle, pas de points supplémentaires" forKey:@"Visual confirmation, no extra points"];
        [eventTexts setObject:@"Equipage retardé" forKey:@"Crew delayed"];
        [eventTexts setObject:@"Informatique a été vérifié" forKey:@"Computer was checked"];
        [eventTexts setObject:@"Retour à la base en sécurité" forKey:@"Returned to base safely"];
        [eventTexts setObject:@"Score: somme des valeurs des menaces" forKey:@"Score: sum value of threats"];
        [eventTexts setObject:@"   soustrayez 2 points par joueur éliminé" forKey:@"   subtract knocked out players times two,"];
        [eventTexts setObject:@"   soustrayez 1 point par robot désactivé" forKey:@"   subtract disabled battlebots,"];
        [eventTexts setObject:@"   soustrayez les dégâts reçus," forKey:@"   subtract number of damage markers,"];
        [eventTexts setObject:@"   comptez double la zone la plus endommagée" forKey:@"   counting the worst zone twice"];
        [eventTexts setObject:@"Expérience: 1/10 du score, arrondir à l’inférieur" forKey:@"Experience: 1/10 of score, round down"];
        [eventTexts setObject:@"Vaisseau détruit" forKey:@"Ship destroyed"];
        [eventTexts setObject:@"Menace interne" forKey:@"Internal threat"];
        [eventTexts setObject:@"interne" forKey:@"internal"];
        [eventTexts setObject:@"nterne" forKey:@"nternal"];
        [eventTexts setObject:@"Menace interne sérieuse" forKey:@"Serious internal threat"];
        [eventTexts setObject:@"Menace " forKey:@"Threat "];
        [eventTexts setObject:@"Menace sérieuse " forKey:@"Serious threat "];
        [eventTexts setObject:@"zone " forKey:@"zone "];
        [eventTexts setObject:@"blanche" forKey:@"white"];
        [eventTexts setObject:@"rouge" forKey:@"red"];
        [eventTexts setObject:@"bleue" forKey:@"blue"];
        [eventTexts setObject:@"Confirmation visuelle" forKey:@"Visual Confirmation"];
        [eventTexts setObject:@"Début Hyperespace" forKey:@"Early Hyperspace"];
        [eventTexts setObject:@"Roquette lancée" forKey:@"Launched rocket"];
        [eventTexts setObject:@"Ordinateur OK" forKey:@"Checked computer"];
        [eventTexts setObject:@"Hyperspace" forKey:@"Hyperspace"];
        [eventTexts setObject:@"Visuel" forKey:@"Visual"];
        [eventTexts setObject:@"équipage" forKey:@"crew"];
        [eventTexts setObject:@"Menace de" forKey:@"Threat from"];
        [eventTexts setObject:@"Ordinateur non vérifié, en retard" forKey:@"Computer not checked, delayed"];
        [eventTexts setObject:@"avancées" forKey:@"advances"];
        [eventTexts setObject:@"ajouter" forKey:@"add"];
        [eventTexts setObject:@"pour confirmation visuelle" forKey:@"for visual confirmation"];
        [eventTexts setObject:@"plus" forKey:@"plus"];
        [eventTexts setObject:@"pour difficulté de la mission" forKey:@"for mission difficulty"];
        [eventTexts setObject:@"Confirmation visuelle" forKey:@"Visual confirmation"];
        [eventTexts setObject:@"points" forKey:@"points"];
        [eventTexts setObject:@"Rocket a lancé, va frapper à" forKey:@"Rocket launched, will strike"];
        [eventTexts setObject:@"menace" forKey:@"threat"];
        [eventTexts setObject:@"détruite" forKey:@"destroyed"];
        [eventTexts setObject:@"survécu" forKey:@"survived"];
    }
    else if ([soundPath rangeOfString:@"German"].location != NSNotFound) {
        [eventTexts setObject:@"" forKey:@""];
        [eventTexts setObject:@"Vorbereitung der Mission" forKey:@"preparing mission"];
        [eventTexts setObject:@"Starten Sie die 1. Phase" forKey:@"Begin first phase"];
        [eventTexts setObject:@"1. Phase endet in einer Minute" forKey:@"First phase ends in 1 minute"];
        [eventTexts setObject:@"1. Phase endet in 20 Sekunden" forKey:@"First phase ends in 20 seconds"];
        [eventTexts setObject:@"1. Phase endet in 7 Sekunden" forKey:@"First phase ends in 7 seconds"];
        [eventTexts setObject:@"Mit 2. Phase beginnen" forKey:@"Begin second phase"];
        [eventTexts setObject:@"2. Phase endet in einer Minute" forKey:@"Second phase ends in 1 minute"];
        [eventTexts setObject:@"2. Phase endet in 20 Sekunden" forKey:@"Second phase ends in 20 seconds"];
        [eventTexts setObject:@"2. Phase endet in 7 Sekunden" forKey:@"Second phase ends in 7 seconds"];
        [eventTexts setObject:@"Mit 3. Phase beginnen" forKey:@"Begin third phase"];
        [eventTexts setObject:@"Operation endet in einer Minute" forKey:@"Operation ends in 1 minute"];
        [eventTexts setObject:@"Operation endet in 20 Sekunden" forKey:@"Operation ends in 20 seconds"];
        [eventTexts setObject:@"Operation endet in 7 Sekunden" forKey:@"Operation ends in 7 seconds"];
        [eventTexts setObject:@"Mission beendet" forKey:@"Operation has ended"];
        [eventTexts setObject:@"Eingehende Daten" forKey:@"Incoming data"];
        [eventTexts setObject:@"Kommunikation ausgefallen" forKey:@"Communications system down"];
        [eventTexts setObject:@"Kommunikation wiederhergestellt" forKey:@"Communications restored"];
        [eventTexts setObject:@"Datenübertragung" forKey:@"Data transfer"];
        [eventTexts setObject:@"Datenübertragung beendet" forKey:@"Data transfer complete"];
        [eventTexts setObject:@"Alle Systeme auf Anfangsposition" forKey:@"Reset the ship"];
        [eventTexts setObject:@"Früher Sprung zum Hyperraum" forKey:@"Early jump to hyperspace"];
        [eventTexts setObject:@"Manschaft handelt" forKey:@"Perform crew actions"];
        [eventTexts setObject:@"Aktivieren Sie die letzte Rakete" forKey:@"Resolve last rocket"];
        [eventTexts setObject:@"Aktivieren Sie die Rakete" forKey:@"Resolve rocket"];
        [eventTexts setObject:@"Aktivieren Sie die Rakete und Laser" forKey:@"Resolve rocket and laser fire"];
        [eventTexts setObject:@"Aktivieren Sie die Laser Systeme" forKey:@"Resolve laser fire"];
        [eventTexts setObject:@"Rakete hat nicht getroffen" forKey:@"Rocket hits nothing"];
        [eventTexts setObject:@"Bewegen Sie die Rakete" forKey:@"Move rocket"];
        [eventTexts setObject:@"Computer gewartet" forKey:@"Computer checked"];
        [eventTexts setObject:@"Schiff wirf früh springen" forKey:@"Ship will jump early"];
        [eventTexts setObject:@"Sichtbestätigung, keine Extra-Punkte" forKey:@"Visual confirmation, no extra points"];
        [eventTexts setObject:@"Mannschaft aufgehalten" forKey:@"Crew delayed"];
        [eventTexts setObject:@"Computer gewartet" forKey:@"Computer was checked"];
        [eventTexts setObject:@"Sichere Rückkehr zur Basis" forKey:@"Returned to base safely"];
        [eventTexts setObject:@"Punktzahl: Summe aller Bedrohungen" forKey:@"Score: sum value of threats"];
        [eventTexts setObject:@"   minus 2 Punkte pro bewusstlosem Spieler" forKey:@"   subtract knocked out players times two,"];
        [eventTexts setObject:@"   Ausgeschaltete Battlebots abziehen" forKey:@"   subtract disabled battlebots,"];
        [eventTexts setObject:@"   Anzahl der Schadensmarker abziehen" forKey:@"   subtract number of damage markers,"];
        [eventTexts setObject:@"   Meistbeschädigte Zone zählt doppelt" forKey:@"   counting the worst zone twice"];
        [eventTexts setObject:@"Erfahrung: 10% des Punkte, abgerundet" forKey:@"Experience: 1/10 of score, round down"];
        [eventTexts setObject:@"Schiff zerstört" forKey:@"Ship destroyed"];
        [eventTexts setObject:@"Interne Bedrohung" forKey:@"Internal threat"];
        [eventTexts setObject:@"interne" forKey:@"internal"];
        [eventTexts setObject:@"nterne" forKey:@"nternal"];
        [eventTexts setObject:@"Ernsthafte interne Bedrohung" forKey:@"Serious internal threat"];
        [eventTexts setObject:@"Bedrohung " forKey:@"Threat "];
        [eventTexts setObject:@"Ernsthafte Bedrohung " forKey:@"Serious threat "];
        [eventTexts setObject:@"Zone " forKey:@"zone "];
        [eventTexts setObject:@"Weiss" forKey:@"white"];
        [eventTexts setObject:@"Rot" forKey:@"red"];
        [eventTexts setObject:@"Blau" forKey:@"blue"];
        [eventTexts setObject:@"Sichtbestätigung" forKey:@"Visual Confirmation"];
        [eventTexts setObject:@"Früher Hyperraum" forKey:@"Early Hyperspace"];
        [eventTexts setObject:@"Rakete gestartet" forKey:@"Launched rocket"];
        [eventTexts setObject:@"Computer gewartet" forKey:@"Checked computer"];
        [eventTexts setObject:@"Hyperraum" forKey:@"Hyperspace"];
        [eventTexts setObject:@"Visuell" forKey:@"Visual"];
        [eventTexts setObject:@"Mannschaft" forKey:@"crew"];
        [eventTexts setObject:@"Bedrohung von" forKey:@"Threat from"];
        [eventTexts setObject:@"Computerfehler, Mannschaft aufgehalten" forKey:@"Computer not checked, delayed"];
        [eventTexts setObject:@"nähert sich" forKey:@"advances"];
        [eventTexts setObject:@"Add" forKey:@"add"];
        [eventTexts setObject:@"für Schwierigkeitsgrad" forKey:@"for visual confirmation"];
        [eventTexts setObject:@"plus" forKey:@"plus"];
        [eventTexts setObject:@"für Mission Schwierigkeiten" forKey:@"for mission difficulty"];
        [eventTexts setObject:@"Sichtbestätigung" forKey:@"Visual confirmation"];
        [eventTexts setObject:@"Punkte" forKey:@"points"];
        [eventTexts setObject:@"Rakete gestartet, trifft bei " forKey:@"Rocket launched, will strike"];
        [eventTexts setObject:@"Bedr." forKey:@"threat"];
        [eventTexts setObject:@"zerstört" forKey:@"destroyed"];
        [eventTexts setObject:@"überlebt" forKey:@"survived"];
    }
    else if ([soundPath rangeOfString:@"Spanish"].location != NSNotFound) {
        [eventTexts setObject:@"" forKey:@""];
        [eventTexts setObject:@"Preparando misión" forKey:@"preparing mission"];
        [eventTexts setObject:@"Inicia la primera fase" forKey:@"Begin first phase"];
        [eventTexts setObject:@"La primera fase acabará en un minuto" forKey:@"First phase ends in 1 minute"];
        [eventTexts setObject:@"La primera fase acabará en 20 seg" forKey:@"First phase ends in 20 seconds"];
        [eventTexts setObject:@"La primera fase acabará en 7 seg" forKey:@"First phase ends in 7 seconds"];
        [eventTexts setObject:@"Inicia la segunda fase" forKey:@"Begin second phase"];
        [eventTexts setObject:@"La segunda fase acabará en un minuto" forKey:@"Second phase ends in 1 minute"];
        [eventTexts setObject:@"La segunda fase acabará en 20 seg" forKey:@"Second phase ends in 20 seconds"];
        [eventTexts setObject:@"La segunda fase acabará en 7 seg" forKey:@"Second phase ends in 7 seconds"];
        [eventTexts setObject:@"Inicia la tercera fase" forKey:@"Begin third phase"];
        [eventTexts setObject:@"La operación acabará en un minuto" forKey:@"Operation ends in 1 minute"];
        [eventTexts setObject:@"La operación acabará en 20 seg" forKey:@"Operation ends in 20 seconds"];
        [eventTexts setObject:@"La operación acabará en 7 seg" forKey:@"Operation ends in 7 seconds"];
        [eventTexts setObject:@"Ha acabado la operación" forKey:@"Operation has ended"];
        [eventTexts setObject:@"Recibiendo datos" forKey:@"Incoming data"];
        [eventTexts setObject:@"Sistema de comunicaciones inactivo" forKey:@"Communications system down"];
        [eventTexts setObject:@"Comunicaciones restituidas" forKey:@"Communications restored"];
        [eventTexts setObject:@"Transferencia de datos" forKey:@"Data transfer"];
        [eventTexts setObject:@"Transferencia de datos completada" forKey:@"Data transfer complete"];
        [eventTexts setObject:@"Reinicia la nave" forKey:@"Reset the ship"];
        [eventTexts setObject:@"Salto anticipado al hiperespacio" forKey:@"Early jump to hyperspace"];
        [eventTexts setObject:@"Realiza las acciones de la tripulación" forKey:@"Perform crew actions"];
        [eventTexts setObject:@"Resuelve el último cohete" forKey:@"Resolve last rocket"];
        [eventTexts setObject:@"Resuelve el cohete" forKey:@"Resolve rocket"];
        [eventTexts setObject:@"Resuelve el cohete y el disparo del láser" forKey:@"Resolve rocket and laser fire"];
        [eventTexts setObject:@"Resuelve el disparo del láser" forKey:@"Resolve laser fire"];
        [eventTexts setObject:@"El cohete no impacta" forKey:@"Rocket hits nothing"];
        [eventTexts setObject:@"Mueve el cohete" forKey:@"Move rocket"];
        [eventTexts setObject:@"Equipo comprobado" forKey:@"Computer checked"];
        [eventTexts setObject:@"La nave saltará anticipadamente" forKey:@"Ship will jump early"];
        [eventTexts setObject:@"Confirmación visual, no hay puntos adicionales" forKey:@"Visual confirmation, no extra points"];
        [eventTexts setObject:@"Tripulación demorada" forKey:@"Crew delayed"];
        [eventTexts setObject:@"El equipo fue comprobado" forKey:@"Computer was checked"];
        [eventTexts setObject:@"Regreso seguro a la base" forKey:@"Returned to base safely"];
        [eventTexts setObject:@"Puntuación: suma el valor de las amenazas" forKey:@"Score: sum value of threats"];
        [eventTexts setObject:@"   Resta jugadores caídos dos veces," forKey:@"   subtract knocked out players times two,"];
        [eventTexts setObject:@"   Resta los robots averiados," forKey:@"   subtract disabled battlebots,"];
        [eventTexts setObject:@"   Resta el número de marcadores de daño," forKey:@"   subtract number of damage markers,"];
        [eventTexts setObject:@"   Contando la peor zona dos veces" forKey:@"   counting the worst zone twice"];
        [eventTexts setObject:@"Experiencia: 1/10 de la puntuación," forKey:@"Experience: 1/10 of score, round down"];
        [eventTexts setObject:@"   redondeado hacia abajo" forKey:@"Experience: line 2"];
        [eventTexts setObject:@"Nave destruida" forKey:@"Ship destroyed"];
        [eventTexts setObject:@"Amenaza interna" forKey:@"Internal threat"];
        [eventTexts setObject:@"interna" forKey:@"internal"];
        [eventTexts setObject:@"nterna" forKey:@"nternal"];
        [eventTexts setObject:@"Amenaza grave interna" forKey:@"Serious internal threat"];
        [eventTexts setObject:@"Amenaza " forKey:@"Threat "];
        [eventTexts setObject:@"Amenaza grave " forKey:@"Serious threat "];
        [eventTexts setObject:@"zona " forKey:@"zone "];
        [eventTexts setObject:@"blanca" forKey:@"white"];
        [eventTexts setObject:@"roja" forKey:@"red"];
        [eventTexts setObject:@"azul" forKey:@"blue"];
        [eventTexts setObject:@"Confirmación Visual" forKey:@"Visual Confirmation"];
        [eventTexts setObject:@"Hiperespacio antes" forKey:@"Early Hyperspace"];
        [eventTexts setObject:@"Cohete lanzado" forKey:@"Launched rocket"];
        [eventTexts setObject:@"Equipo comprobado" forKey:@"Checked computer"];
        [eventTexts setObject:@"Hiperespacio" forKey:@"Hyperspace"];
        [eventTexts setObject:@"Visual" forKey:@"Visual"];
        [eventTexts setObject:@"tripulación" forKey:@"crew"];
        [eventTexts setObject:@"La amenaza desde" forKey:@"Threat from"];
        [eventTexts setObject:@"Equipo no comprobado, demorado" forKey:@"Computer not checked, delayed"];
        [eventTexts setObject:@"avanza" forKey:@"advances"];
        [eventTexts setObject:@"añade" forKey:@"add"];
        [eventTexts setObject:@"por confirmación visual" forKey:@"for visual confirmation"];
        [eventTexts setObject:@"más" forKey:@"plus"];
        [eventTexts setObject:@"por la dificultad de la misión" forKey:@"for mission difficulty"];
        [eventTexts setObject:@"Confirmación Visual" forKey:@"Visual confirmation"];
        [eventTexts setObject:@"puntos" forKey:@"points"];
        [eventTexts setObject:@"Cohete lanzado, impactará en" forKey:@"Rocket launched, will strike"];
        [eventTexts setObject:@"amenaza" forKey:@"threat"];
        [eventTexts setObject:@"nula" forKey:@"destroyed"];
        [eventTexts setObject:@"pasada" forKey:@"survived"];
    }
    else if ([soundPath rangeOfString:@"Italian"].location != NSNotFound) {
        [eventTexts setObject:@"" forKey:@""];
        [eventTexts setObject:@"Preparazione missione" forKey:@"preparing mission"];
        [eventTexts setObject:@"Prego, iniziate la prima fase" forKey:@"Begin first phase"];
        [eventTexts setObject:@"Fine prima fase tra un minuto" forKey:@"First phase ends in 1 minute"];
        [eventTexts setObject:@"Fine prima fase tra 20 secondi" forKey:@"First phase ends in 20 seconds"];
        [eventTexts setObject:@"Fine prima fase tra 7 secondi" forKey:@"First phase ends in 7 seconds"];
        [eventTexts setObject:@"Prego, iniziate la seconda fase" forKey:@"Begin second phase"];
        [eventTexts setObject:@"Fine seconda fase tra un minuto" forKey:@"Second phase ends in 1 minute"];
        [eventTexts setObject:@"Fine seconda fase tra 20 secondi" forKey:@"Second phase ends in 20 seconds"];
        [eventTexts setObject:@"Fine seconda fase tra 7 secondi" forKey:@"Second phase ends in 7 seconds"];
        [eventTexts setObject:@"Prego, iniziate la terza fase" forKey:@"Begin third phase"];
        [eventTexts setObject:@"L'operazione termina tra un minuto" forKey:@"Operation ends in 1 minute"];
        [eventTexts setObject:@"Fine operazione tra 20 secondi" forKey:@"Operation ends in 20 seconds"];
        [eventTexts setObject:@"Fine operazione tra 7 secondi" forKey:@"Operation ends in 7 seconds"];
        [eventTexts setObject:@"Missione completata" forKey:@"Operation has ended"];
        [eventTexts setObject:@"Dati in arrivo" forKey:@"Incoming data"];
        [eventTexts setObject:@"Malfunzionamento comunicazioni"  forKey:@"Communications system down"];
        [eventTexts setObject:@"Comunicazioni ripristinate" forKey:@"Communications restored"];
        [eventTexts setObject:@"Trasferimento dati" forKey:@"Data transfer"];
        [eventTexts setObject:@"Trasferimento dati completato" forKey:@"Data transfer complete"];
        [eventTexts setObject:@"Prego, ripristinare l'astronave" forKey:@"Reset the ship"];
        [eventTexts setObject:@"Salto nell'iperspazio anticipato" forKey:@"Early jump to hyperspace"];
        [eventTexts setObject:@"Svolgere le azioni dell'equipaggio" forKey:@"Perform crew actions"];
        [eventTexts setObject:@"Risolvere l'ultimo missile" forKey:@"Resolve last rocket"];
        [eventTexts setObject:@"Risolvere il lancio dei missili" forKey:@"Resolve rocket"];
        [eventTexts setObject:@"Risolvere lancio missili e fuoco laser " forKey:@"Resolve rocket and laser fire"];
        [eventTexts setObject:@"Risolvere il fuoco dei laser" forKey:@"Resolve laser fire"];
        [eventTexts setObject:@"Il missile non ha colpito" forKey:@"Rocket hits nothing"];
        [eventTexts setObject:@"Muovere i missili" forKey:@"Move rocket"];
        [eventTexts setObject:@"Controllo computer effettuato" forKey:@"Computer checked"];
        [eventTexts setObject:@"L'astronave effettuerà un salto anticipato" forKey:@"Ship will jump early"];
        [eventTexts setObject:@"Conferma visiva, nessun punto extra" forKey:@"Visual confirmation, no extra points"];
        [eventTexts setObject:@"L'equipaggio è ritardato" forKey:@"Crew delayed"];
        [eventTexts setObject:@"Il computer è stato controllato" forKey:@"Computer was checked"];
        [eventTexts setObject:@"Rientro alla base con successo" forKey:@"Returned to base safely"];
        [eventTexts setObject:@"Punteggio: sommare il valore delle minacce" forKey:@"Score: sum value of threats"];
        [eventTexts setObject:@"   sottrarre due volte l'equipaggio svenuto," forKey:@"   subtract knocked out players times two,"];
        [eventTexts setObject:@"   sottrarre il numero di droni disattivati," forKey:@"   subtract disabled battlebots,"];
        [eventTexts setObject:@"   sottrarre il numero di segnalini danno," forKey:@"   subtract number of damage markers,"];
        [eventTexts setObject:@"   contando due volte la zona peggiore" forKey:@"   counting the worst zone twice"];
        [eventTexts setObject:@"Esperienza: 1/10 del punteggio" forKey:@"Experience: 1/10 of score, round down"];
        [eventTexts setObject:@"   arrotondato per difetto," forKey:@"Experience: line 2"];
        [eventTexts setObject:@"Astronave distrutta" forKey:@"Ship destroyed"];
        [eventTexts setObject:@"Minaccia interna" forKey:@"Internal threat"];
        [eventTexts setObject:@"interna" forKey:@"internal"];
        [eventTexts setObject:@"nterna" forKey:@"nternal"];
        [eventTexts setObject:@"Minaccia interna grave" forKey:@"Serious internal threat"];
        [eventTexts setObject:@"Minaccia " forKey:@"Threat "];
        [eventTexts setObject:@"Minaccia grave " forKey:@"Serious threat "];
        [eventTexts setObject:@"zona " forKey:@"zone "];
        [eventTexts setObject:@"bianca" forKey:@"white"];
        [eventTexts setObject:@"rossa" forKey:@"red"];
        [eventTexts setObject:@"blu" forKey:@"blue"];
        [eventTexts setObject:@"Conferma visiva" forKey:@"Visual Confirmation"];
        [eventTexts setObject:@"Iperspazio anticipato" forKey:@"Early Hyperspace"];
        [eventTexts setObject:@"Missile lanciato" forKey:@"Launched rocket"];
        [eventTexts setObject:@"Computer controllato" forKey:@"Checked computer"];
        [eventTexts setObject:@"Iperspazio" forKey:@"Hyperspace"];
        [eventTexts setObject:@"Visiva" forKey:@"Visual"];
        [eventTexts setObject:@"equipaggio" forKey:@"crew"];
        [eventTexts setObject:@"Minaccia da" forKey:@"Threat from"];
        [eventTexts setObject:@"Computer non controllato, vedi" forKey:@"Computer not checked, delayed"];
        [eventTexts setObject:@"avanza" forKey:@"advances"];
        [eventTexts setObject:@"aumentare" forKey:@"add"];
        [eventTexts setObject:@"per conferma visiva" forKey:@"for visual confirmation"];
        [eventTexts setObject:@"più" forKey:@"plus"];
        [eventTexts setObject:@"per la difficoltà della missione " forKey:@"for mission difficulty"];
        [eventTexts setObject:@"Corferma visiva" forKey:@"Visual confirmation"];
        [eventTexts setObject:@"punti" forKey:@"points"];
        [eventTexts setObject:@"Missile lanciato, colpirà" forKey:@"Rocket launched, will strike"];
        [eventTexts setObject:@"minaccia" forKey:@"threat"];
        [eventTexts setObject:@"eliminata" forKey:@"destroyed"];
        [eventTexts setObject:@"evasa" forKey:@"survived"];
    }
    else if ([soundPath rangeOfString:@"Czech"].location != NSNotFound) {
        [eventTexts setObject:@"" forKey:@""];
        [eventTexts setObject:@"Připravte se na misi" forKey:@"preparing mission"];
        [eventTexts setObject:@"Zahájena první fáze operace" forKey:@"Begin first phase"];
        [eventTexts setObject:@"Konec první fáze za jednu minutu" forKey:@"First phase ends in 1 minute"];
        [eventTexts setObject:@"Konec první fáze za dvacet vteřin" forKey:@"First phase ends in 20 seconds"];
        [eventTexts setObject:@"Konec první fáze za sedm vteřin" forKey:@"First phase ends in 7 seconds"];
        [eventTexts setObject:@"Zahájena druhá fáze" forKey:@"Begin second phase"];
        [eventTexts setObject:@"Konec druhé fáze za jednu minutu" forKey:@"Second phase ends in 1 minute"];
        [eventTexts setObject:@"Konec druhé fáze za dvacet vteřin" forKey:@"Second phase ends in 20 seconds"];
        [eventTexts setObject:@"Konec druhé fáze za sedm vteřin" forKey:@"Second phase ends in 7 seconds"];
        [eventTexts setObject:@"Zahájena třetí fáze" forKey:@"Begin third phase"];
        [eventTexts setObject:@"Konec operace za jednu minutu" forKey:@"Operation ends in 1 minute"];
        [eventTexts setObject:@"Konec operace za dvacet vteřin" forKey:@"Operation ends in 20 seconds"];
        [eventTexts setObject:@"Konec operace za sedm vteřin" forKey:@"Operation ends in 7 seconds"];
        [eventTexts setObject:@"Operace ukončena" forKey:@"Operation has ended"];
        [eventTexts setObject:@"Příchozí data" forKey:@"Incoming data"];
        [eventTexts setObject:@"Ztráta spojení"  forKey:@"Communications system down"];
        [eventTexts setObject:@"Spojení obnoveno" forKey:@"Communications restored"];
        [eventTexts setObject:@"Přenos dat" forKey:@"Data transfer"];
        [eventTexts setObject:@"Přenos dat ukončen" forKey:@"Data transfer complete"];
        [eventTexts setObject:@"Přestavte loď do výchozího rozestavení" forKey:@"Reset the ship"];
        [eventTexts setObject:@"Předčasný vstup do hyperprostoru" forKey:@"Early jump to hyperspace"];
        [eventTexts setObject:@"Proveďte akce posádky" forKey:@"Perform crew actions"];
        [eventTexts setObject:@"Vyhodnoťte poslední raketu" forKey:@"Resolve last rocket"];
        [eventTexts setObject:@"Vyhodnoťte střelbu raketou" forKey:@"Resolve rocket"];
        [eventTexts setObject:@"Vyhodnoťte střelbu raketou a z laserů" forKey:@"Resolve rocket and laser fire"];
        [eventTexts setObject:@"Vyhodnoťte střelbu z laserů" forKey:@"Resolve laser fire"];
        [eventTexts setObject:@"Raketa nic nezasáhla" forKey:@"Rocket hits nothing"];
        [eventTexts setObject:@"Posuňte raketu" forKey:@"Move rocket"];
        [eventTexts setObject:@"Počítač kontrolován" forKey:@"Computer checked"];
        [eventTexts setObject:@"Předčasný návrat" forKey:@"Ship will jump early"];
        [eventTexts setObject:@"Vizuální potvrzení, žádné extra body" forKey:@"Visual confirmation, no extra points"];
        [eventTexts setObject:@"Posádka je zdržena" forKey:@"Crew delayed"];
        [eventTexts setObject:@"Počítač byl zkontrolován" forKey:@"Computer was checked"];
        [eventTexts setObject:@"Bezpečný návrat na základnu" forKey:@"Returned to base safely"];
        [eventTexts setObject:@"Skóre: sečtěte body ohrožení" forKey:@"Score: sum value of threats"];
        [eventTexts setObject:@"   mínus 2 body za vyřazenou postavu" forKey:@"   subtract knocked out players times two,"];
        [eventTexts setObject:@"   mínus 1 bod za každé poškozené roboty" forKey:@"   subtract disabled battlebots,"];
        [eventTexts setObject:@"   mínus všechna poškození lodi" forKey:@"   subtract number of damage markers,"];
        [eventTexts setObject:@"   největší poškození jsou za 2 body" forKey:@"   counting the worst zone twice"];
        [eventTexts setObject:@"Zkušenost: vydělte skóre deseti," forKey:@"Experience: 1/10 of score, round down"];
        [eventTexts setObject:@"   zaokrouhlete dolů" forKey:@"Experience: line 2"];
        [eventTexts setObject:@"Loď zničena" forKey:@"Ship destroyed"];
        [eventTexts setObject:@"Vnitřní ohrožení" forKey:@"Internal threat"];
        [eventTexts setObject:@"vnitřní" forKey:@"internal"];
        [eventTexts setObject:@"nitřní" forKey:@"nternal"];
        [eventTexts setObject:@"Vážné vnitřní ohrožení" forKey:@"Serious internal threat"];
        [eventTexts setObject:@"Ohrožení " forKey:@"Threat "];
        [eventTexts setObject:@"Vážné ohrožení " forKey:@"Serious threat "];
        [eventTexts setObject:@"v " forKey:@"zone "];
        [eventTexts setObject:@"bílé zóně" forKey:@"white"];
        [eventTexts setObject:@"červené zóně" forKey:@"red"];
        [eventTexts setObject:@"modré zóně" forKey:@"blue"];
        [eventTexts setObject:@"Vizuální potvrzení" forKey:@"Visual Confirmation"];
        [eventTexts setObject:@"Předčasný hyper" forKey:@"Early Hyperspace"];
        [eventTexts setObject:@"Odpálená raketa" forKey:@"Launched rocket"];
        [eventTexts setObject:@"Kontrola počítače" forKey:@"Checked computer"];
        [eventTexts setObject:@"Hyperprostor" forKey:@"Hyperspace"];
        [eventTexts setObject:@"Vizuální" forKey:@"Visual"];
        [eventTexts setObject:@"z posádky" forKey:@"crew"];
        [eventTexts setObject:@"Ohrožení z" forKey:@"Threat from"];
        [eventTexts setObject:@"Zdržení, nezkontrolován počítač!" forKey:@"Computer not checked, delayed"];
        [eventTexts setObject:@"se posunulo" forKey:@"advances"];
        [eventTexts setObject:@"přidat" forKey:@"add"];
        [eventTexts setObject:@"body za vizuální potvrzení" forKey:@"for visual confirmation"];
        [eventTexts setObject:@"přičtěte" forKey:@"plus"];
        [eventTexts setObject:@"obtížnosti mise" forKey:@"for mission difficulty"];
        [eventTexts setObject:@"Vizuální potvrzení" forKey:@"Visual confirmation"];
        [eventTexts setObject:@"body" forKey:@"points"];
        [eventTexts setObject:@"Raketa odpálena, zásah za" forKey:@"Rocket launched, will strike"];
        [eventTexts setObject:@"ohrožení" forKey:@"threat"];
        [eventTexts setObject:@"zničeno" forKey:@"destroyed"];
        [eventTexts setObject:@"přežilo" forKey:@"survived"];
    }
    else if ([soundPath rangeOfString:@"Russian"].location != NSNotFound) {
        [eventTexts setObject:@"" forKey:@""];
        [eventTexts setObject:@"Приготовьтесь к заданию" forKey:@"preparing mission"];
        [eventTexts setObject:@"Пожалуйста, начните первую фазу" forKey:@"Begin first phase"];
        [eventTexts setObject:@"Завершение первой фазы через 1 минуту" forKey:@"First phase ends in 1 minute"];
        [eventTexts setObject:@"Завершение первой фазы через 20 секунд" forKey:@"First phase ends in 20 seconds"];
        [eventTexts setObject:@"Завершение первой фазы через 7 секунд" forKey:@"First phase ends in 7 seconds"];
        [eventTexts setObject:@"Начните вторую фазу" forKey:@"Begin second phase"];
        [eventTexts setObject:@"Завершение второй фазы через 1 минуту" forKey:@"Second phase ends in 1 minute"];
        [eventTexts setObject:@"Завершение второй фазы через 20 секунд" forKey:@"Second phase ends in 20 seconds"];
        [eventTexts setObject:@"Завершение второй фазы через 7 секунд" forKey:@"Second phase ends in 7 seconds"];
        [eventTexts setObject:@"Начните третью фазу" forKey:@"Begin third phase"];
        [eventTexts setObject:@"Завершение операции через 1 минуту" forKey:@"Operation ends in 1 minute"];
        [eventTexts setObject:@"Завершение операции через 20 секунд" forKey:@"Operation ends in 20 seconds"];
        [eventTexts setObject:@"Завершение операции через 7 секунд" forKey:@"Operation ends in 7 seconds"];
        [eventTexts setObject:@"Задание завершено" forKey:@"Operation has ended"];
        [eventTexts setObject:@"Входящие данные" forKey:@"Incoming data"];
        [eventTexts setObject:@"Система связи повреждена"  forKey:@"Communications system down"];
        [eventTexts setObject:@"Связь восстановлена" forKey:@"Communications restored"];
        [eventTexts setObject:@"Передача данных" forKey:@"Data transfer"];
        [eventTexts setObject:@"Передача данных завершена" forKey:@"Data transfer complete"];
        [eventTexts setObject:@"Верните корабль в начальное состояние" forKey:@"Reset the ship"];
        [eventTexts setObject:@"Ранний прыжок в гиперпространство" forKey:@"Early jump to hyperspace"];
        [eventTexts setObject:@"Выполните действия экипажа" forKey:@"Perform crew actions"];
        [eventTexts setObject:@"Используйте последнюю ракету" forKey:@"Resolve last rocket"];
        [eventTexts setObject:@"Запуск ракет" forKey:@"Resolve rocket"];
        [eventTexts setObject:@"Огонь лазерных пушек и запуск ракет" forKey:@"Resolve rocket and laser fire"];
        [eventTexts setObject:@"Огонь лазерных пушек" forKey:@"Resolve laser fire"];
        [eventTexts setObject:@"Ракета не нашла цель" forKey:@"Rocket hits nothing"];
        [eventTexts setObject:@"Переместите выпущенную ракету" forKey:@"Move rocket"];
        [eventTexts setObject:@"Скринсейвер сброшен" forKey:@"Computer checked"];
        [eventTexts setObject:@"Корабль совершит ранний прыжок" forKey:@"Ship will jump early"];
        [eventTexts setObject:@"Визуальное подтверждение, нет дополнительных очков" forKey:@"Visual confirmation, no extra points"];
        [eventTexts setObject:@"Задержка экипажа" forKey:@"Crew delayed"];
        [eventTexts setObject:@"Скринсейвер был сброшен" forKey:@"Computer was checked"];
        [eventTexts setObject:@"Успешное возвращение на базу" forKey:@"Returned to base safely"];
        [eventTexts setObject:@"Очки: просуммируйте ценность угроз" forKey:@"Score: sum value of threats"];
        [eventTexts setObject:@"   вычтите дважды уничтоженных игроков," forKey:@"   subtract knocked out players times two,"];
        [eventTexts setObject:@"   вычтите уничтоженных боевых ботов," forKey:@"   subtract disabled battlebots,"];
        [eventTexts setObject:@"   вычтите количество маркеров повреждений," forKey:@"   subtract number of damage markers,"];
        [eventTexts setObject:@"   посчитайте худшую зону дважды" forKey:@"   counting the worst zone twice"];
        [eventTexts setObject:@"Опыт: 1/10 очков с округлением в" forKey:@"Experience: 1/10 of score, round down"];
        [eventTexts setObject:@"   меньшую сторону" forKey:@"Experience: line 2"];
        [eventTexts setObject:@"Корабль уничтожен" forKey:@"Ship destroyed"];
        [eventTexts setObject:@"Внутренняя угроза" forKey:@"Internal threat"];
        [eventTexts setObject:@"bнутренняя" forKey:@"internal"];
        [eventTexts setObject:@"нутренняя" forKey:@"nternal"];
        [eventTexts setObject:@"Серьезная внутренняя угроза" forKey:@"Serious internal threat"];
        [eventTexts setObject:@"Угроза " forKey:@"Threat "];
        [eventTexts setObject:@"Серьезная угроза " forKey:@"Serious threat "];
        [eventTexts setObject:@"" forKey:@"zone "];
        [eventTexts setObject:@"" forKey:@"white"];
        [eventTexts setObject:@"" forKey:@"red"];
        [eventTexts setObject:@"" forKey:@"blue"];
        [eventTexts setObject:@"красный сектор" forKey:@"red zone"];
        [eventTexts setObject:@"cиний сектор" forKey:@"blue zone"];
        [eventTexts setObject:@"белый сектор" forKey:@"white zone"];
        [eventTexts setObject:@"Визуальное подтверждение" forKey:@"Visual Confirmation"];
        [eventTexts setObject:@"Ранний прыжок в гиперпространство" forKey:@"Early Hyperspace"];
        [eventTexts setObject:@"Ракета запущена" forKey:@"Launched rocket"];
        [eventTexts setObject:@"Скринсейвер сброшен" forKey:@"Checked computer"];
        [eventTexts setObject:@"Гиперпространство" forKey:@"Hyperspace"];
        [eventTexts setObject:@"Зрители" forKey:@"Visual"];
        [eventTexts setObject:@"члена экипажа" forKey:@"crew"];
        [eventTexts setObject:@"Угроза" forKey:@"Threat from"];
        [eventTexts setObject:@"Скринсейвер не был сброшен, задержка экипажа" forKey:@"Computer not checked, delayed"];
        [eventTexts setObject:@"приближается" forKey:@"advances"];
        [eventTexts setObject:@"Добавьте" forKey:@"add"];
        [eventTexts setObject:@"очка за визуальное подтверждение" forKey:@"for visual confirmation"];
        [eventTexts setObject:@"+" forKey:@"plus"];
        [eventTexts setObject:@"за сложность миссии" forKey:@"for mission difficulty"];
        [eventTexts setObject:@"Визуальное подтверждение" forKey:@"Visual confirmation"];
        [eventTexts setObject:@"очки" forKey:@"points"];
        [eventTexts setObject:@"Ракета запущена, поражение цели в" forKey:@"Rocket launched, will strike"];
        [eventTexts setObject:@"yгроза" forKey:@"threat"];
        [eventTexts setObject:@"ликвидирована" forKey:@"destroyed"];
        [eventTexts setObject:@"не уничтожена" forKey:@"survived"];
    }
}

- (NSString *)eventText:(NSString *)givenText {
    NSString *translatedText = [eventTexts objectForKey:givenText];
    if (translatedText) {
        return translatedText;
    }
    return givenText;
}

// -----------------

- (void)dealloc {
    [missionData dealloc];
    [threats dealloc];
    [pastMissionData dealloc];
    [missionTimer dealloc];
    [timerLabel dealloc];
    [eventLabel dealloc];
    [tableView dealloc];
    [soundPath dealloc];
    [currentSound dealloc];
    [missionSounds dealloc];
    [threatSounds dealloc];
    [queuedSounds dealloc];
    [eventTexts dealloc];
    [super dealloc];
}

// -----------------

#pragma mark -
#pragma mark Table View Data Source Methods
- (NSInteger)tableView:(UITableView *)tv numberOfRowsInSection:(NSInteger)section {
    return [pastMissionData count];
}

- (UITableViewCell *)tableView:(UITableView *)tv cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *SimpleTableIdentifier = @"SimpleTableIndentifier";

    LogTableViewCell *cell = [self.tableView dequeueReusableCellWithIdentifier:SimpleTableIdentifier];
    if (!cell) {
        [self.tableView registerNib:[UINib nibWithNibName:@"LogTableViewCell" bundle:nil] forCellReuseIdentifier:SimpleTableIdentifier];
        cell = [self.tableView dequeueReusableCellWithIdentifier:SimpleTableIdentifier];
    }
    
    return cell;
}

-(void)tableView:(UITableView *)tableView willDisplayCell:(nonnull LogTableViewCell *)cell forRowAtIndexPath:(nonnull NSIndexPath *)indexPath {
    NSUInteger row = [indexPath row];
    if (pastMissionData.count > row) {
        static NSRegularExpression *regex = nil;
        if (!regex) {
            regex = [[NSRegularExpression alloc] initWithPattern:@"^(\\d+:\\d+)\\s+(.*)$" options:0 error:nil];
        }

        NSString *information = [pastMissionData objectAtIndex:row];
        NSTextCheckingResult *firstMatch = [regex firstMatchInString:information options:0 range:NSMakeRange(0, [information length])];
        if (firstMatch) {
            cell.timeLabel.text = [information substringWithRange:[firstMatch rangeAtIndex:1]];
            cell.eventLabel.text = [information substringWithRange:[firstMatch rangeAtIndex:2]];
            cell.eventLabel.adjustsFontSizeToFitWidth = YES;
            cell.walkthroughLabel.text = @"";
        }
        else {
            cell.timeLabel.text = @"";
            cell.eventLabel.text = @"";
            cell.walkthroughLabel.text = information;
            cell.walkthroughLabel.adjustsFontSizeToFitWidth = YES;
        }
    }
}

@end
