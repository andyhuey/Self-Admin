//
//  SelfAdminModel.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "Constants.h"
@class TrialData;

@interface SelfAdminModel : NSObject

// setup variables
@property (nonatomic, copy) NSString *label1;	// drug
@property (nonatomic, copy) NSString *label2;	// money
@property (nonatomic, copy) NSString *subjectID;
@property (nonatomic) NSInteger sessionLength;	// minutes
@property (nonatomic) NSInteger numberOfTrials;
@property (nonatomic, readonly) NSMutableArray<TrialData *> *trialList;

// trial results
@property (nonatomic, copy) NSDate *sessionStartTime;
@property (nonatomic, copy) NSDate *sessionEndTime;
@property (nonatomic) NSInteger breakPt1;
@property (nonatomic) NSInteger breakPt2;
@property (nonatomic) NSInteger choiceCount1;	// completed trials per option
@property (nonatomic) NSInteger choiceCount2;
@property (nonatomic, readonly) NSMutableString *rptData;

-(void) initTrialList;
-(BOOL) isPrArrayValid;
-(BOOL) isPrArrayProgressive;
-(NSString *) imagePathForOption: (SAOption)option index: (NSInteger)index;
-(NSString *) writeResultsToFile;

@end
