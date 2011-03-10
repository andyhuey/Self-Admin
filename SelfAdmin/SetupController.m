//
//  SetupController.m
//  SelfAdmin
//
//  Created by Andrew Huey on 3/6/11.
//  Copyright 2011 EVI. All rights reserved.
//

#import "SetupController.h"
#import "SelfAdminModel.h"

@implementation SetupController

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

- (IBAction) sessionLengthValueChanged:(id)sender {
	int myValue = [sender intValue];
	//NSLog(@"myValue = %d ", myValue);
	[sessionLengthField setIntValue: myValue];
	[sessionLengthStepper setIntValue: myValue];
	//NSLog(@"sessionLengthStepper = %d", [sessionLengthStepper intValue]);
}

- (IBAction) numberOfTrialsValueChanged:(id)sender {
	int myValue = [sender intValue];
	[numberOfTrialsField setIntValue: myValue];
	[numberOfTrialsStepper setIntValue: myValue];
}

-(IBAction) cancelButtonPressed:(id)sender {
	// close the window and the app.
	// http://bit.ly/hQmPpR -- could just hook this up in IB.
	[NSApp terminate: nil];
}

-(void) toggleSetupFields: (BOOL) enable {
	[label1Field setEnabled: enable];
	[label2Field setEnabled: enable];
	[subjectIDField setEnabled: enable];
	[sessionLengthField setEnabled: enable];
	[numberOfTrialsField setEnabled: enable];
	[sessionLengthStepper setEnabled: enable];
	[numberOfTrialsStepper setEnabled: enable];
	
	[nextButton setEnabled: enable];
}

-(void) toggleProgRatioList: (BOOL) enable {
	[prTableView setEnabled: enable];
	[okButton setEnabled: enable];
}

-(BOOL) showNonProgressiveWarning {
	// return true to continue, false to go back
	int iResponse = 
	NSRunAlertPanel(@"Warning", 
					@"Non-increasing progressive ratio detected.",
					@"Continue", @"Cancel", /*ThirdButtonHere:*/nil
					/*, args for a printf-style msg go here */);
	switch(iResponse) {
		case NSAlertDefaultReturn:    /* user pressed Continue */
			return YES;
			break;
		case NSAlertAlternateReturn:  /* user pressed Cancel */
			break;
		case NSAlertOtherReturn:      /* user pressed the third button */
			break;
		case NSAlertErrorReturn:      /* an error occurred */
			break;
	}
	return NO;
}
	
-(IBAction) nextButtonPressed:(id)sender {
	// validate input fields
	int nTrials = [numberOfTrialsField intValue];
	if (nTrials < 1 || nTrials > 100)
		return;
	
	// populate PR list	
	[prTableView reloadData];
	
	// enable PR list and OK button
	[self toggleProgRatioList:YES];
	
	// disable other fields
	[self toggleSetupFields:NO]; 
}

-(IBAction) okButtonPressed:(id)sender {
	// validate PR values
	
	// show warning if not progressive.
	if ([self showNonProgressiveWarning] == NO) {
		return;
	}
	
	// save values to model.
	// pass pointer to (or copy of) model object along to TrialController.
	// close this window & show the trial window.
	// (the trial controller should actually be showing the trial window...)
	[setupWindow orderOut:self];
	[trialWindow makeKeyAndOrderFront: self];
}

- (NSInteger)numberOfRowsInTableView:(NSTableView *)aTableView {
	if (!aTableView) return 0;
	// TODO: return 0, maybe, before 'next' is hit.
	// then, return value from # of trials box.
	int nTrials = [numberOfTrialsField intValue];
	return MAX(0, nTrials);
	//return 100;
}

- (id)			tableView:(NSTableView *)aTableView 
objectValueForTableColumn:(NSTableColumn *)aTableColumn 
			   row:(NSInteger)rowIndex {
	// TODO: much to do here...
	if (aTableColumn == trialNumCol) {
		return [NSString stringWithFormat:@"%d", rowIndex];
	} else {
		return nil;
	}
}


-(void) awakeFromNib {
	//NSLog(@"wakey wakey!");
	// not sure if I'm doing this right...
	self.saModel = [[SelfAdminModel new] autorelease];
}

// not sure if I need this...
-(void) dealloc {
	// set stuff to nil...
	self.saModel = nil;	//?
	[super dealloc];
}
@end
