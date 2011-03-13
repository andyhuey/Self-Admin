//
//  TrialController.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/12/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "TrialController.h"
#import "Constants.h"
#import "SelfAdminModel.h"

@implementation TrialController
-(SelfAdminModel *) saModel {
	return saModel;
}
 
-(void) setSaModel:(SelfAdminModel *) newSaModel {
	if (saModel != newSaModel) {
		[newSaModel retain];
		[saModel release];
		saModel = newSaModel;
	}
}

-(void) showTrialWindow {
	// this should be called from the setup controller, 
	// to pass control to the trial controller.
	//NSLog(@"label1=%@, label2=%@", saModel.label1, saModel.label2);
	[trialWindow makeKeyAndOrderFront: self];
	
	NSString *instFldVal = [[NSString alloc] initWithFormat: InstructionMsg, saModel.label1, saModel.label2];
	instructionFld.stringValue = instFldVal;
	[instFldVal release];
	
	[drugButton setTitle: saModel.label1];
	[moneyButton setTitle: saModel.label2];
	[drugButton sizeToFit];
	[moneyButton sizeToFit];
	
	sessionStartTime = [NSDate date];
	sessionTimeoutTime = [[NSDate alloc] initWithTimeIntervalSinceNow: (saModel.sessionLength * 60)];
}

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
	[sessionStartTime release];
	sessionStartTime = nil;
	[sessionTimeoutTime release];
	sessionTimeoutTime = nil;
	[super dealloc];
}

@end
