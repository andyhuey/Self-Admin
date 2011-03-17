//
//  TrialData.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/12/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>


@interface TrialData : NSObject {
	NSInteger index;
	NSInteger prValue;
	NSInteger option;
	NSInteger latency;
	NSInteger clickCount;
	NSNumber *rateOfResponse;
}

// getters and setters
-(NSInteger) index;
-(void) setIndex:(NSInteger) index;

-(NSInteger) prValue;
-(void) setPrValue:(NSInteger) prValue;

-(NSInteger) option;
-(void) setOption:(NSInteger) option;

-(NSInteger) latency;
-(void) setLatency:(NSInteger) latency;

-(NSInteger) clickCount;
-(void) setClickCount:(NSInteger) clickCount;

-(NSNumber *) rateOfResponse;
-(void) setRateOfResponse:(NSNumber *) rateOfResponse;

-(id) initWithIndex: (NSInteger) newIndex;

@end
