//
//  TrialWindowView.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/13/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "TrialWindowView.h"
#import "TrialController.h"

@implementation TrialWindowView

- (void)mouseDown:(NSEvent *)theEvent {
	[self.trialCtrl handleMouseClick];
}

@end
