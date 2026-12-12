//
//  TrialWindowView.m
//  SelfAdmin
//
//  Copyright 2026 Andrew Huey. All rights reserved.
//

#import "TrialWindowView.h"
#import "TrialController.h"

@implementation TrialWindowView

- (void)mouseDown:(NSEvent *)theEvent {
	[self.trialCtrl handleMouseClick];
}

@end
