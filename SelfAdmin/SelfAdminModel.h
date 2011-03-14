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
	//setup variables
	NSString *label1;	// drug
	NSString *label2;	// money
	NSString *subjectID;
	NSInteger sessionLength;
	NSInteger numberOfTrials;
	NSMutableArray *trialList;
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

// useful methods
-(void) initTrialList;
-(BOOL) isPrArrayValid;
-(BOOL) isPrArrayProgressive;
-(NSString *)getImageFilePathForTrial: (int)option: (int)index;

@end
