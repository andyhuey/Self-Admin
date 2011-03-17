//
//  TrialData.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/12/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "TrialData.h"

@implementation TrialData

// -- getters and setters

-(NSInteger) index {
	return index;
}
-(void) setIndex:(NSInteger) newIndex {
	index = newIndex;
}

-(NSInteger) prValue {
	return prValue;
}
-(void) setPrValue:(NSInteger) newPrValue {
	prValue = newPrValue;
}

-(NSInteger) option {
	return option;
}
-(void) setOption:(NSInteger) newOption {
	option = newOption;
}

-(NSInteger) latency {
	return latency;
}
-(void) setLatency:(NSInteger) newLatency {
	latency = newLatency;
	//NSLog(@"set latency to %d", latency);
}

-(NSInteger) clickCount {
	return clickCount;
}
-(void) setClickCount:(NSInteger) newClickCount {
	clickCount = newClickCount;
}

-(NSNumber *) rateOfResponse {
	return rateOfResponse;
}
-(void) setRateOfResponse:(NSNumber *) newRateOfResponse {
	if (rateOfResponse != newRateOfResponse) {
		[rateOfResponse release];
		rateOfResponse = [newRateOfResponse copy];
	}
}
	

// -- init and dealloc

-(id) initWithIndex: (NSInteger) newIndex  {
	if (self = [super init]) {
		index = newIndex;
		prValue = -1;
		option = -1;
		latency = -1;
		clickCount = -1;
		rateOfResponse = [[NSNumber alloc] initWithInt: -1];
	}
	return self;
}

-(id) init {
	return [self initWithIndex:-1];
}

-(void) dealloc {
	[rateOfResponse release];
	rateOfResponse = nil;
	
	[super dealloc];
}

@end
