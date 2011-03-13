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
#import "TrialData.h"
#import "TrialWindowView.h"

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
}

-(void)showBeginScreen:(BOOL)isBegin {
	[beginButton setHidden: !isBegin];
	
	[drugImageView setHidden:isBegin];
	[moneyImageView setHidden:isBegin];
	[drugButton setHidden:isBegin];
	[moneyButton setHidden:isBegin];
	[instructionFld setHidden:isBegin];
	[timeRemFld setHidden:isBegin];
}

-(void)showTrialScreen {
	[drugImageView setHidden:YES];
	[moneyImageView setHidden:YES];
	[drugButton setHidden:YES];
	[moneyButton setHidden:YES];
}

-(void) startTrialChoice {
	// start latency timer for trial
	NSLog(@"in startTrialChoice");
	latencyStartTime = [[NSDate date] retain];
}

-(void) endTrialChoice:(int)choice {
	NSLog(@"in endTrialChoice");
	// end latency timer for current trial
	NSTimeInterval timeElapsed = -[latencyStartTime timeIntervalSinceNow];
	int iSecsElapsed = lroundf(timeElapsed);
	//NSLog(@"latency: %f", timeElapsed);
	//NSLog(@"latency int: %d", iSecsElapsed);
	TrialData *td = [saModel.trialList objectAtIndex:currentTrialNo];
	td.latency = iSecsElapsed;
	td.option = choice;
	
	[latencyStartTime release];
	latencyStartTime = nil;
	
	// how many clicks?
	if (choice == OptionDrug) {
		TrialData *td1 = [saModel.trialList objectAtIndex:drugIndex];
		currTargetClicks = td1.prValue;
		drugIndex++;
	} else {
		TrialData *td1 = [saModel.trialList objectAtIndex:moneyIndex];
		currTargetClicks = td1.prValue;
		moneyIndex++;
	}
	
	// tell the mouse click handler that we care about mouse clicks right now.
	countClicks = YES;
	
	// start trial timer
	trialStartTime = [NSDate date];
	clickCounter = 0;
	
	// hide & show appropriate stuff...
}

-(void) endCurrentTrial {
	countClicks = NO;	// stop counting
	// end trial timer
	// save data
	// reset counters
	// if this was the last trial, go to summary screen, else start next trial
}

-(void) handleMouseClick {
	if (countClicks) {
		NSLog(@"in handleMouseClick");
		clickCounter++;
		if (clickCounter >= currTargetClicks) {
			[self endCurrentTrial];
		}
	}
}

-(void) sessionTimerMethod {
	NSTimeInterval timeLeft = [sessionTimeoutTime timeIntervalSinceNow];
	//NSLog(@"time left: %f", timeLeft);
	// is time up?  
	if (timeLeft <= 0) {
		// if so, invalidate timer and end session.
		if (sessionTimer != nil) {
			[sessionTimer invalidate];
			sessionTimer = nil;
		}
		didSessionTimeout = YES;
	} else {
		// update timeRemFld countdown
		int totSeconds = (int)timeLeft;
		int seconds = totSeconds % 60;
		int minutes = totSeconds / 60;
		NSString *timeRemFldVal = [[NSString alloc] 
								   initWithFormat: TimeRemMsg, minutes, seconds];
		timeRemFld.stringValue = timeRemFldVal;
		[timeRemFldVal release];
		
	}
}

-(void) startSession {
	// start session timer
	didSessionTimeout = NO;
	sessionStartTime = [NSDate date];
	sessionTimeoutTime = [[NSDate alloc] initWithTimeIntervalSinceNow: (saModel.sessionLength * 60)];
	sessionTimer = 
	[NSTimer scheduledTimerWithTimeInterval: 1
									   target: self
									 selector: @selector(sessionTimerMethod)
									 userInfo: nil
									  repeats: YES];
	
	// first trial
	currentTrialNo = 0;
	drugIndex = 0;
	moneyIndex = 0;
	countClicks = NO;
}	

-(IBAction) beginButtonPressed:(id)sender {
	[self showBeginScreen:NO];
	[self startSession];
	[self startTrialChoice];
}

-(IBAction) drugButtonPressed:(id)sender {
	[self endTrialChoice:OptionDrug];
}

-(IBAction) moneyButtonPressed:(id)sender {
	[self endTrialChoice:OptionMoney];
}

-(void) awakeFromNib {
	//NSLog(@"wakey wakey!");
	//saModel = [[SelfAdminModel alloc] init];
	[self showBeginScreen:YES];
	countClicks = NO;
}

-(void) dealloc {
	//[saModel release];
	//saModel = nil;
	[sessionStartTime release];
	sessionStartTime = nil;
	[sessionTimeoutTime release];
	sessionTimeoutTime = nil;
	if (latencyStartTime != nil) {
		[latencyStartTime release];
		latencyStartTime = nil;
	}
	[super dealloc];
}

@end
