//
//  TrialController.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/12/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "TrialController.h"

@implementation TrialController

-(void)ShowBeginScreen:(BOOL)isBegin {
	[beginButton setHidden: !isBegin];
	
	[drugImageView setHidden:isBegin];
	[moneyImageView setHidden:isBegin];
	[drugButton setHidden:isBegin];
	[moneyButton setHidden:isBegin];
	[instructionFld setHidden:isBegin];
	[timeRemFld setHidden:isBegin];
}

-(IBAction) beginButtonPressed:(id)sender {
	// start session timer
	// start latency timer for first trial
	[self ShowBeginScreen:NO];
}

-(IBAction) drugButtonPressed:(id)sender {
}

-(IBAction) moneyButtonPressed:(id)sender {
}


-(void) awakeFromNib {
	//NSLog(@"wakey wakey!");
	//saModel = [[SelfAdminModel alloc] init];
	[self ShowBeginScreen:YES];
}

-(void) dealloc {
	//[saModel release];
	//saModel = nil;
	[super dealloc];
}

@end
