//
//  TrialData.h
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "Constants.h"

// One row of the session: the progressive-ratio value entered for row `index`,
// and the results of trial number `index`. (See SelfAdminModel for how the PR
// values are shared between the two options.)
@interface TrialData : NSObject

@property (nonatomic) NSInteger index;
@property (nonatomic) NSInteger prValue;
@property (nonatomic) SAOption option;
@property (nonatomic) NSTimeInterval latency;	// seconds from the choice screen to the choice
@property (nonatomic) NSInteger clickCount;
@property (nonatomic, copy) NSNumber *rateOfResponse;

// The subject reached the click target (a trial cut off by the timeout isn't).
@property (nonatomic, readonly, getter=isCompleted) BOOL completed;

-(instancetype) initWithIndex: (NSInteger) newIndex NS_DESIGNATED_INITIALIZER;

@end
