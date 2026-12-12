//
//  Constants.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import <Foundation/Foundation.h>

// The two options the subject chooses between. Internally option 1 is "drug"
// and option 2 is "money"; the on-screen labels are set by the operator.
// The raw values are written to the results file.
typedef NS_ENUM(NSInteger, SAOption) {
	SAOptionNone = -1,
	SAOptionDrug = 1,
	SAOptionMoney = 2,
};

// Why a session ended.
typedef NS_ENUM(NSInteger, SASessionEndReason) {
	SASessionEndReasonNone = 0,			// not ended yet
	SASessionEndReasonCompleted,		// all trials done
	SASessionEndReasonTimedOut,			// the session length ran out
	SASessionEndReasonStopped,			// ended early by the operator (quitting the app)
};

// What the trial window shows while the subject clicks (a setup option).
// The values are stored in user defaults and match the popup's item tags.
typedef NS_ENUM(NSInteger, SAClickCounter) {
	SAClickCounterNone = 0,				// nothing (as in the 2011 app)
	SAClickCounterCount = 1,			// "Clicks: 3"
	SAClickCounterCountAndTarget = 2,	// "Clicks: 3 of 30"
};

extern NSString * const DefaultSubjectID;
extern SAClickCounter const DefaultClickCounter;
extern NSInteger const DefaultSessionLength;
extern NSInteger const DefaultNumOfTrials;
extern NSInteger const MaxSessionLength;
extern NSInteger const MaxNumOfTrials;
extern NSInteger const NumberOfImages;
extern NSInteger const MaxPrValue;
extern NSInteger const PRScheduleScale;

extern NSString * const ChoiceInstructionMsg;
extern NSString * const TrialInstructionMsg;
extern NSString * const TimeRemMsg;
extern NSString * const ClickCountMsg;
extern NSString * const ClickCountAndTargetMsg;
extern NSString * const ResultsFolderName;
extern NSInteger const MaxResultsFileSuffix;
extern NSUInteger const MaxSubjectIDFileNameLength;
