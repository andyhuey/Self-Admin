//
//  SelfAdminModel.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/6/11.
//  Copyright 2011 EVI. All rights reserved.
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
@property (nonatomic, readonly) NSMutableString *rptData;

-(void) initTrialList;
-(BOOL) isPrArrayValid;
-(BOOL) isPrArrayProgressive;
-(NSString *) imagePathForOption: (SAOption)option index: (NSInteger)index;
-(NSString *) writeResultsToFile;

@end
