//
//  SelfAdminModel.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/6/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>
//@class TrialData;

@interface SelfAdminModel : NSObject {
	// setup variables
	NSString *label1;	// drug
	NSString *label2;	// money
	NSString *subjectID;
	NSInteger sessionLength;
	NSInteger numberOfTrials;
	NSMutableArray *trialList;
	// trial results
	NSDate *sessionStartTime;
	NSDate *sessionEndTime;
	NSInteger breakPt1;
	NSInteger breakPt2;
	NSMutableString* rptData;
}

// getters and setters
-(NSString *) label1;
-(void) setLabel1:(NSString *) label1;

-(NSString *) label2;
-(void) setLabel2:(NSString *) label2;

-(NSString *) subjectID;
-(void) setSubjectID:(NSString *) subjectID;

-(NSInteger) sessionLength;
-(void) setSessionLength:(NSInteger) sessionLength;

-(NSInteger) numberOfTrials;
-(void) setNumberOfTrials:(NSInteger) numberOfTrials;

-(NSMutableArray *) trialList;
-(void) setTrialList:(NSMutableArray *) trialList;

-(NSDate *) sessionStartTime;
-(void) setSessionStartTime:(NSDate *) sessionStartTime;

-(NSDate *) sessionEndTime;
-(void) setSessionEndTime:(NSDate *) sessionEndTime;

-(NSInteger) breakPt1;
-(void) setBreakPt1:(NSInteger) breakPt1;

-(NSInteger) breakPt2;
-(void) setBreakPt2:(NSInteger) breakPt2;

-(NSMutableString *) rptData;
-(void) setRptData:(NSMutableString *) rptData;

// useful methods
-(void) initTrialList;
-(BOOL) isPrArrayValid;
-(BOOL) isPrArrayProgressive;
-(NSString *)getImageFilePathForTrial: (int)option: (int)index;
-(NSString *) writeResultsToFile;

@end
