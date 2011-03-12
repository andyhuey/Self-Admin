//
//  SelfAdminModel.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/6/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "SelfAdminModel.h"


@implementation SelfAdminModel

// getters and setters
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

-(id) init {
	if (self = [super init]) {
		// ...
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
	
	[super dealloc];
}

@end
