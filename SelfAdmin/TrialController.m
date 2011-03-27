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
#import "PrintView.h"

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
	
	[drugButton setTitle: saModel.label1];
	[moneyButton setTitle: saModel.label2];
	[drugButton sizeToFit];
	[moneyButton sizeToFit];	
	[trialNoFld setHidden:YES];
}

-(void)showBeginScreen:(BOOL)isBegin {
	// we only see this screen once, when we first start the process
	[beginButton setHidden: !isBegin];
	
	[drugImageView setHidden:isBegin];
	[moneyImageView setHidden:isBegin];
	[drugButton setHidden:isBegin];
	[moneyButton setHidden:isBegin];
	[instructionFld setHidden:isBegin];
	[timeRemFld setHidden:isBegin];
	
	[trialNoFld setHidden:YES];
}

-(void)showTrialScreen:(int)choice {
	// hide the pictures and buttons
	[drugImageView setHidden:YES];
	[moneyImageView setHidden:YES];
	[drugButton setHidden:YES];
	[moneyButton setHidden:YES];
	
	// show the trial # and instructions
	[trialNoFld setHidden:NO];
	NSString *trialFldVal = [[NSString alloc]
							 initWithFormat:@"Trial # %d", currentTrialNo+1];
	trialNoFld.stringValue = trialFldVal;
	[trialFldVal release];
	
	NSString *instFldVal;
	if (choice == OptionDrug) {		
		instFldVal = [[NSString alloc] 
					  initWithFormat: TrialInstructionMsg, saModel.label1];
	} else {
		instFldVal = [[NSString alloc] 
					  initWithFormat: TrialInstructionMsg, saModel.label2];
	}
	instructionFld.stringValue = instFldVal;
	[instFldVal release];
}

-(void) startTrialChoice {
	NSString *instFldVal = [[NSString alloc] 
							initWithFormat: ChoiceInstructionMsg, saModel.label1, saModel.label2];
	instructionFld.stringValue = instFldVal;
	[instFldVal release];
	
	// show the images
	NSImage *image1 = [[NSImage alloc] initWithContentsOfFile: 
	 [saModel getImageFilePathForTrial: OptionDrug: drugIndex]];
	[drugImageView setImage: image1];
	[image1 release];

	NSImage *image2 = [[NSImage alloc] initWithContentsOfFile: 
					   [saModel getImageFilePathForTrial: OptionMoney: moneyIndex]];
	[moneyImageView setImage: image2];
	[image2 release];
	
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
	NSLog(@"latency int: %d for trial # %d", iSecsElapsed, currentTrialNo);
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
	trialStartTime = [[NSDate date] retain];
	clickCounter = 0;
	
	// hide & show appropriate stuff...
	[self showTrialScreen:choice];
}

-(void) endOfSession {
	NSTimeInterval timeLeft;
	if (sessionTimer != nil) {
		[sessionTimer invalidate];
		sessionTimer = nil;
	}
	NSString *instFldVal;
	if (didSessionTimeout) {
		instFldVal = [[NSString alloc] initWithString:@"Session timed out."];
		timeLeft = 0;
	} else {
		instFldVal = [[NSString alloc] initWithString:@"Session complete."];
		timeLeft = MAX([sessionTimeoutTime timeIntervalSinceNow], 0);
	}
	//instructionFld.stringValue = instFldVal;
	NSLog(@"endOfSession: timeLeft=%f", timeLeft);	
	saModel.sessionStartTime = sessionStartTime;
	//NSLog(@"mark 1 - %@", sessionStartTime);
	NSDate *sessionEndTime = [[NSDate alloc] init];
	saModel.sessionEndTime = sessionEndTime;
	[sessionEndTime release];
	//NSLog(@"mark 2 - %@", saModel.sessionEndTime);
	
	NSString *fileName = [saModel writeResultsToFile];
	NSLog(@"filename=%@", fileName);
	instructionFld.stringValue = 
	[NSString stringWithFormat:@"%@\nData written to %@", instFldVal, fileName];
	[instFldVal release];
	
	// show the final images
	NSImage *image1 = [[NSImage alloc] initWithContentsOfFile: 
					   [saModel getImageFilePathForTrial: OptionDrug: saModel.breakPt1]];
	[drugImageView setImage: image1];
	[drugImageView setHidden:NO];
	[image1 release];
	
	NSImage *image2 = [[NSImage alloc] initWithContentsOfFile: 
					   [saModel getImageFilePathForTrial: OptionMoney: saModel.breakPt2]];
	[moneyImageView setImage: image2];
	[moneyImageView setHidden:NO];
	[image2 release];
	
	[trialNoFld setHidden:YES];
	
	PrintView* prView = [[PrintView alloc] init];
	[prView printResults: [saModel rptData]];
	[prView release];
		
}

-(void) endCurrentTrial {
	NSLog(@"in endCurrentTrial");
	// end trial timer
	NSTimeInterval timeElapsed = -[trialStartTime timeIntervalSinceNow];
	NSLog(@"trial time: %f", timeElapsed);
	//int iSecsElapsed = lroundf(timeElapsed);
	[trialStartTime release];
	trialStartTime = nil;
	// save data
	NSNumber *clickRate = [NSNumber numberWithFloat: clickCounter / timeElapsed];
	TrialData *td = [saModel.trialList objectAtIndex:currentTrialNo];
	td.rateOfResponse = clickRate;
	td.clickCount = clickCounter;
	
	// reset counters
	currentTrialNo++;
	
	// if this was the last trial, go to summary screen, else start next trial
	if (currentTrialNo >= saModel.numberOfTrials) {
		[self endOfSession];
	} else {
		// next trial -
		[self showBeginScreen:NO];
		[self startTrialChoice];
	}
}

-(void) handleMouseClick {
	if (countClicks) {
		clickCounter++;
		NSLog(@"in handleMouseClick - counter=%d", clickCounter);
		NSBeep();
		if (clickCounter >= currTargetClicks) {
			countClicks = NO;	// stop counting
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
		[self endOfSession];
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
	sessionStartTime = [[NSDate alloc] init];	// ajh 2011-03-16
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
	if (trialStartTime != nil) {
		[trialStartTime release];
		trialStartTime = nil;
	}
	[super dealloc];
}

@end
