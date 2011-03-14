//
//  Constants.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/12/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "Constants.h"

NSString * const DefaultSubjectID = @"XXX";
int const DefaultSessionLength = 30;
int const DefaultNumOfTrials = 10;
int const MaxSessionLength = 100;
int const MaxNumOfTrials = 100;
int const NumberOfImages = 11;		// 0 thru 10

int const OptionDrug = 1;
int const OptionMoney = 2;

NSString * const ChoiceInstructionMsg = 
	@"Click on the left of the right option to work for either %@ or %@.";

NSString * const TrialInstructionMsg =
	@"You have selected the %@ option. Please respond by clicking the mouse.";

NSString * const TimeRemMsg = 
	@"Time Remaining: %02d:%02d";

//@implementation Constants
//@end
