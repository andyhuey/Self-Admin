//
//  SelfAdminModel.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "Constants.h"
@class TrialData;

@interface SelfAdminModel : NSObject

// setup variables
@property (nonatomic, copy) NSString *label1;	// drug
@property (nonatomic, copy) NSString *label2;	// money
@property (nonatomic, copy) NSString *subjectID;
@property (nonatomic) NSInteger sessionLength;	// minutes
@property (nonatomic) NSInteger numberOfTrials;
@property (nonatomic) SAClickCounter clickCounter;	// what the subject sees while clicking
@property (nonatomic, readonly) NSMutableArray<TrialData *> *trialList;

// session times (set by SessionEngine)
@property (nonatomic, copy) NSDate *sessionStartTime;
@property (nonatomic, copy) NSDate *sessionEndTime;
@property (nonatomic) SASessionEndReason endReason;

// where the results file goes (set on the setup screen)
@property (nonatomic, copy) NSURL *resultsFolder;

// The operator's label for an option, or "1"/"2" if the label is empty.
-(NSString *) displayLabelForOption: (SAOption)option;

-(void) initTrialList;
// The PR value of each row of trialList (-1 where none is set).
@property (nonatomic, copy) NSArray<NSNumber *> *prValues;
-(BOOL) isPrArrayValid;
-(BOOL) isPrArrayProgressive;
-(NSString *) imagePathForOption: (SAOption)option index: (NSInteger)index;

// Results, from completed trials only.
// Break point: the highest click count reached for the option (0 if none).
-(NSInteger) breakPointForOption: (SAOption)option;
// Choices earned: how many trials of the option were completed.
-(NSInteger) choicesEarnedForOption: (SAOption)option;

@end
