//
//  TrialController.h
//  SelfAdmin
//
//  Created by Andrew Huey on 3/12/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import <Cocoa/Cocoa.h>
@class SelfAdminModel;
@class TrialWindowView;

@interface TrialController : NSObject {
	SelfAdminModel *saModel;
	
	IBOutlet NSWindow *trialWindow;
	IBOutlet TrialWindowView *trWinView;
	
	IBOutlet NSImageView *drugImageView;
	IBOutlet NSImageView *moneyImageView;
	
	IBOutlet NSButton *beginButton;
	IBOutlet NSButton *drugButton;
	IBOutlet NSButton *moneyButton;
	
	IBOutlet NSTextField *instructionFld;
	IBOutlet NSTextField *timeRemFld;
	IBOutlet NSTextField *trialNoFld;
	
	NSDate *sessionStartTime;
	NSDate *sessionTimeoutTime;
	NSTimer *sessionTimer;
	BOOL didSessionTimeout;
	
	int currentTrialNo;			// this is incremented with every trial
	int drugIndex;				// these two are incremented with every drug or money trial
	int moneyIndex;
	BOOL countClicks;
	int currTargetClicks;		// this is the target # of clicks for the current trial
	int clickCounter;			// this is the counter for the current trial
	
	NSDate *latencyStartTime;
	NSDate *trialStartTime;
}

-(SelfAdminModel *) saModel;
-(void) setSaModel:(SelfAdminModel *) saModel;

-(void) showTrialWindow;
-(void) handleMouseClick;

-(IBAction) beginButtonPressed:(id)sender;
-(IBAction) drugButtonPressed:(id)sender;
-(IBAction) moneyButtonPressed:(id)sender;

@end
