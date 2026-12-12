//
//  TrialData.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import "TrialData.h"

@implementation TrialData

-(instancetype) initWithIndex: (NSInteger) newIndex {
	if (self = [super init]) {
		_index = newIndex;
		_prValue = -1;
		_option = SAOptionNone;
		_latency = -1;
		_clickCount = -1;
		_rateOfResponse = @(-1);
	}
	return self;
}

-(BOOL) isCompleted {
	return self.clickCount > 0;
}

-(instancetype) init {
	return [self initWithIndex:-1];
}

@end
