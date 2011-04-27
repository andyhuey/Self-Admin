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
#import "PrintView.h"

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

-(NSDate *) sessionStartTime {
	return sessionStartTime;
}

-(void) setSessionStartTime:(NSDate *) newSessionStartTime {
	if (sessionStartTime != newSessionStartTime) {
		[sessionStartTime release];
		sessionStartTime = [newSessionStartTime copy];
	}
}

-(NSDate *) sessionEndTime {
	return sessionEndTime;
}

-(void) setSessionEndTime:(NSDate *) newSessionEndTime {
	if (sessionEndTime != newSessionEndTime) {
		[sessionEndTime release];
		sessionEndTime = [newSessionEndTime copy];
	}
}

-(NSInteger) breakPt1 {
	return breakPt1;
}

-(void) setBreakPt1:(NSInteger) newBreakPt1 {
	breakPt1 = newBreakPt1;
}

-(NSInteger) breakPt2 {
	return breakPt2;
}

-(void) setBreakPt2:(NSInteger) newBreakPt2 {
	breakPt2 = newBreakPt2;
}

-(NSMutableString *) rptData {
	return [[rptData retain] autorelease];
}

-(void) setRptData:(NSMutableString *) newRptData {
	if (rptData != newRptData) {
		[rptData release];
		rptData = [newRptData copy];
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
	//NSLog(@"path=%@",path);
	if (option == OptionDrug) {
		//NSLog(@"%@",[NSString stringWithFormat: @"%@/images/drug%d.png", path, index]);
		return [NSString stringWithFormat: @"%@/images/drug%d.png", path, index];
	} else if (option == OptionMoney) {
		return [NSString stringWithFormat: @"%@/images/money%d.png", path, index];
	} else {
		return nil;
	}
}

-(NSString *) writeResultsToFile {
	//NSMutableString* 
	//rptData = [[NSMutableString alloc] init];
	[rptData appendFormat:@"Data Summary for subject ID %@\n", subjectID];
	
	// ajh 2011-04-26: fancier date handling...
	NSDateFormatter *fmtDT = [[NSDateFormatter alloc] init];
	[fmtDT setFormatterBehavior:NSDateFormatterBehavior10_4];
	[fmtDT setDateFormat:@"MM/dd/yyyy hh:mm:ss a"];	
	
	[rptData appendString:@"Session start: "];
	[rptData appendString: [fmtDT stringFromDate: sessionStartTime]];
	[rptData appendString:@"\nSession end:   "];
	[rptData appendString: [fmtDT stringFromDate: sessionEndTime]];
	
	//[rptData appendFormat:@"Session start: %@\n", sessionStartTime];
	//[rptData appendFormat:@"Session end:   %@\n\n", sessionEndTime];
	
	[rptData appendString:@"\n\nTrial #   Choice    PR Value   Rate      Latency\n"];
	[rptData appendString:@"-------   ------    --------   ----      -------\n"];
	
	NSNumberFormatter *fmtRate = [[NSNumberFormatter alloc] init];
	[fmtRate setNumberStyle:NSNumberFormatterDecimalStyle];
	[fmtRate setFormat:@"##0.00"];

	self.breakPt1 = 0;
	self.breakPt2 = 0;
	int nValidTrials = 0;
	int nTotLatency = 0;
	float nTotRate = 0;
	for (int i=0; i< [trialList count]; i++) {
		TrialData *td = [trialList objectAtIndex: i];
		if (td.clickCount <= 0) {
			continue;
		}
		[rptData appendFormat:@"%5d %7d %9d", i+1, td.option, td.clickCount];
		[rptData appendFormat:@"        %@", [fmtRate stringFromNumber: td.rateOfResponse]];
		[rptData appendFormat:@" %9d\n", td.latency];
		//NSLog(@"latency = %d", td.latency);
		if (td.option == 1) {
			self.breakPt1 = MAX(self.breakPt1, td.clickCount);
		} else {
			self.breakPt2 = MAX(self.breakPt2, td.clickCount);
		}
		nValidTrials++;
		nTotLatency += td.latency;
		nTotRate += [td.rateOfResponse floatValue]; 
	}
	[rptData appendString:@"\n"];
	[fmtRate release];
	
	if (nValidTrials > 0) {
		[rptData appendFormat:@"Average rate of response: %1.2f\n", nTotRate / nValidTrials];
		[rptData appendFormat:@"Average latency to choose: %d\n", nTotLatency / nValidTrials];
	}
	[rptData appendFormat:@"[1] %@ break point: %d\n", label1, self.breakPt1];
	[rptData appendFormat:@"[2] %@ break point: %d\n", label2, self.breakPt2];

	NSBundle* bundle = [NSBundle mainBundle];
	NSString* path = [[bundle bundlePath] stringByDeletingLastPathComponent];
	
	NSMutableString *fileName = [[NSMutableString alloc] init];
	NSDateFormatter *fmtFN = [[NSDateFormatter alloc] init];
	[fmtFN setFormatterBehavior:NSDateFormatterBehavior10_4];	// 2011-04-26
	[fmtFN setDateFormat:@"MMddyyyy"];
	
	[fileName appendString: path];
	[fileName appendFormat: @"/%@.", subjectID];
	[fileName appendString: [fmtFN stringFromDate: sessionStartTime]];
	[fileName appendFormat: @".TXT"];
	
	//NSLog(@"rptData=%@", rptData);
	NSError *error;
	[rptData writeToFile: fileName
			  atomically:YES 
				encoding:NSUnicodeStringEncoding 
				   error:&error];
	
	[fmtFN release];
	NSString *rv = [NSString stringWithString: fileName];
	[fileName release];
	return rv; 
}

// -- init and dealloc
-(id) init {
	if (self = [super init]) {
		trialList = [[NSMutableArray alloc] initWithCapacity: MaxNumOfTrials];
		rptData = [[NSMutableString alloc] init];
		//sessionStartTime = [[NSDate alloc] init];
		//sessionEndTime = [[NSDate alloc] init];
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
	
	[self.sessionStartTime release];
	[self.sessionEndTime release];
	
	[self.rptData release];
	self.rptData = nil;
	
	// don't need to do this. array does it for you...
	/*for (int i=0; i < numberOfTrials; i++) {
		[[trialList objectAtIndex:i] release];
	}*/	
	
	[trialList release];
	trialList = nil;
	
	[super dealloc];
}

@end
