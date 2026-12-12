//
//  Constants.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/12/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "Constants.h"

NSString * const DefaultSubjectID = @"XXX";
NSInteger const DefaultSessionLength = 30;
NSInteger const DefaultNumOfTrials = 10;
NSInteger const MaxSessionLength = 100;
NSInteger const MaxNumOfTrials = 100;
NSInteger const NumberOfImages = 11;		// 0 thru 10

NSString * const ChoiceInstructionMsg =
	@"Click on the left of the right option to work for either %@ or %@.";

NSString * const TrialInstructionMsg =
	@"You have selected the %@ option. Please respond by clicking the mouse.";

NSString * const TimeRemMsg =
	@"Time Remaining: %02ld:%02ld";
