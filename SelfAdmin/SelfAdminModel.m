//
//  SelfAdminModel.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/6/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "SelfAdminModel.h"
#import "Constants.h"
#import "TrialData.h"

@implementation SelfAdminModel

// -- getters and setters
-(NSString *) label1 {
	return [[label1 retain] autorelease];
}

-(void) setLabel1:(NSString *) newLabel1 {
	if (label1 != newLabel1) {
		[label1 release];
		label1 = [newLabel1 copy];
	}
}

-(NSString *) label2 {
	return [[label2 retain] autorelease];
}

-(void) setLabel2:(NSString *) newLabel2 {
	if (label2 != newLabel2) {
		[label2 release];
		label2 = [newLabel2 copy];
	}
}

-(NSString *) subjectID {
	return [[subjectID retain] autorelease];
}

-(void) setSubjectID:(NSString *) newSubjectID {
	if (subjectID != newSubjectID) {
		[subjectID release];
		subjectID = [newSubjectID copy];
	}
}

-(NSInteger) sessionLength {
	return sessionLength;
}

-(void) setSessionLength:(NSInteger)newSessionLength {
	sessionLength = newSessionLength;
}

-(NSInteger) numberOfTrials {
	return numberOfTrials;
}

-(void) setNumberOfTrials:(NSInteger)newNumberOfTrials {
	numberOfTrials = newNumberOfTrials;
}

-(NSMutableArray *) trialList {
	return trialList;
}

-(void) setTrialList:(NSMutableArray *) newTrialList {
	if (trialList != newTrialList) {
        [trialList release];
        trialList = [newTrialList mutableCopy];
    }
}

// -- useful methods...
-(void) initTrialList {
	// assume it's already init'd, and that we already have # of trials set.
	for (int i=0; i < numberOfTrials; i++) {
		TrialData *td = [[TrialData alloc] initWithIndex: i];
		[trialList addObject:td];
		[td release];	// maybe.
	}
}

-(BOOL) isPrArrayValid {
	// returns true if array contains valid values
	for (int i=0; i< [trialList count]; i++) {
		TrialData *td = [trialList objectAtIndex: i];
		int iCurrVal = td.prValue;
		//NSLog(@"iCurrVal = %d", iCurrVal);
		if (iCurrVal <= 0 || iCurrVal >= 99999) {
			return NO;
		}
	}
	return YES;
}

-(BOOL) isPrArrayProgressive {
	// returns true if array is progressive
	int iPrevVal = 0;
	for (int i=0; i< [trialList count]; i++) {
		TrialData *td = [trialList objectAtIndex: i];
		int iCurrVal = td.prValue;
		//NSLog(@"iCurrVal = %d", iCurrVal);
		if (iCurrVal <= iPrevVal) {
			return NO;
		}
		iPrevVal = iCurrVal;
	}
	return YES;
}

-(NSString *)getImageFilePathForTrial: (int)option: (int)index {
	if (index >= NumberOfImages)
		index = NumberOfImages - 1;
	NSBundle* bundle = [NSBundle mainBundle];
	NSString* path = [[bundle bundlePath] stringByDeletingLastPathComponent];
	NSLog(@"path=%@",path);
	if (option == OptionDrug) {
		//NSLog(@"%@",[NSString stringWithFormat: @"%@/images/drug%d.png", path, index]);
		return [NSString stringWithFormat: @"%@/images/drug%d.png", path, index];
	} else if (option == OptionMoney) {
		return [NSString stringWithFormat: @"%@/images/money%d.png", path, index];
	} else {
		return nil;
	}
}

// -- init and dealloc
-(id) init {
	if (self = [super init]) {
		trialList = [[NSMutableArray alloc] initWithCapacity: MaxNumOfTrials];
	}
	return self;
}

-(void) dealloc {
	[self.label1 release];
	self.label1 = nil;
	[self.label2 release];
	self.label2 = nil;
	[self.subjectID release];
	self.subjectID = nil;
	
	// don't need to do this. array does it for you...
	/*for (int i=0; i < numberOfTrials; i++) {
		[[trialList objectAtIndex:i] release];
	}*/	
	
	[trialList release];
	trialList = nil;
	
	[super dealloc];
}

@end
