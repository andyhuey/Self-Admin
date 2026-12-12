//
//  Constants.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import "Constants.h"

NSString * const DefaultSubjectID = @"XXX";
SAClickCounter const DefaultClickCounter = SAClickCounterCount;
NSInteger const DefaultSessionLength = 30;
NSInteger const DefaultNumOfTrials = 10;
NSInteger const MaxSessionLength = 100;
NSInteger const MaxNumOfTrials = 100;
NSInteger const MaxPrValue = 99998;		// valid PR values: 1 to this
NSInteger const PRScheduleScale = 10;	// default schedule = Richardson & Roberts x 10
NSInteger const NumberOfImages = 11;		// 0 thru 10

NSString * const ChoiceInstructionMsg =
	@"Click on the left or the right option to work for either %@ or %@.";

NSString * const TrialInstructionMsg =
	@"You have selected the %@ option. Please respond by clicking the mouse.";

NSString * const ClickCountMsg = @"Clicks: %ld";
NSString * const ClickCountAndTargetMsg = @"Clicks: %ld of %ld";

NSString * const ResultsFolderName = @"SelfAdmin Results";	// in ~/Documents
NSInteger const MaxResultsFileSuffix = 999;			// ID.date.time.999.TXT
NSUInteger const MaxSubjectIDFileNameLength = 100;	// UTF-16 units

NSString * const TimeRemMsg =
	@"Time Remaining: %02ld:%02ld";
