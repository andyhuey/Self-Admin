//
//  TrialData.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/12/11.
//  Copyright 2011 EVI. All rights reserved.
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

-(instancetype) init {
	return [self initWithIndex:-1];
}

@end
