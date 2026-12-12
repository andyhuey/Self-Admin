//
//  TrialData.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/12/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "Constants.h"

// One row of the session: the progressive-ratio value entered for row `index`,
// and the results of trial number `index`. (See SelfAdminModel for how the PR
// values are shared between the two options.)
@interface TrialData : NSObject

@property (nonatomic) NSInteger index;
@property (nonatomic) NSInteger prValue;
@property (nonatomic) SAOption option;
@property (nonatomic) NSInteger latency;
@property (nonatomic) NSInteger clickCount;
@property (nonatomic, copy) NSNumber *rateOfResponse;

-(instancetype) initWithIndex: (NSInteger) newIndex NS_DESIGNATED_INITIALIZER;

@end
